import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotiflac/l10n/l10n.dart';
import 'package:spotiflac/models/settings.dart';
import 'package:spotiflac/models/unified_library_item.dart';
import 'package:spotiflac/providers/download_queue_provider.dart';
import 'package:spotiflac/providers/music_player_provider.dart';
import 'package:spotiflac/providers/playback_provider.dart';
import 'package:spotiflac/providers/settings_provider.dart';
import 'package:spotiflac/screens/queue_tab.dart';
import 'package:spotiflac/services/downloaded_embedded_cover_resolver.dart';
import 'package:spotiflac/services/library_database.dart';
import 'package:spotiflac/services/local_track_batch_actions.dart';
import 'package:spotiflac/services/shell_navigation_service.dart';
import 'package:spotiflac/theme/app_motion.dart';
import 'package:spotiflac/theme/app_tokens.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';
import 'package:spotiflac/utils/adaptive_layout.dart';
import 'package:spotiflac/utils/audio_format_utils.dart';
import 'package:spotiflac/utils/audio_quality_badge_policy.dart';
import 'package:spotiflac/utils/desktop_platform.dart';
import 'package:spotiflac/utils/nav_bar_inset.dart';
import 'package:spotiflac/widgets/animation_utils.dart';
import 'package:spotiflac/widgets/app_alert_dialog.dart';
import 'package:spotiflac/widgets/app_bottom_sheet.dart';
import 'package:spotiflac/widgets/app_icon.dart';
import 'package:spotiflac/widgets/app_icon_button.dart';
import 'package:spotiflac/widgets/app_search_field.dart';
import 'package:spotiflac/widgets/app_sliver_header.dart';
import 'package:spotiflac/widgets/app_snack_bar.dart';
import 'package:spotiflac/widgets/cached_cover_image.dart';
import 'package:spotiflac/widgets/desktop/context_menu.dart';
import 'package:spotiflac/widgets/error_card.dart';
import 'package:spotiflac/widgets/expressive_button.dart';
import 'package:spotiflac/widgets/track_card.dart';

typedef DownloadedTracksLoader =
    Future<({List<DownloadHistoryItem> items, bool hasMore})> Function({
      required String query,
      required String sortMode,
      required int limit,
      required int offset,
    });

/// Top-level Downloads tab with two segments:
/// - Downloaded: tracks saved on device (search, sort, play, delete).
/// - Downloading: active/queued/failed download queue.
class DownloadsTab extends ConsumerStatefulWidget {
  const DownloadsTab({
    super.key,
    this.isTabActive = true,
    this.initialSegment,
    this.downloadedLoader,
    this.onPlayDownloaded,
    this.onDeleteDownloaded,
  });

  final bool isTabActive;
  final int? initialSegment;
  final DownloadedTracksLoader? downloadedLoader;
  final Future<void> Function(DownloadHistoryItem item)? onPlayDownloaded;
  final Future<void> Function(DownloadHistoryItem item)? onDeleteDownloaded;

  @override
  ConsumerState<DownloadsTab> createState() => _DownloadsTabState();
}

class _DownloadsTabState extends ConsumerState<DownloadsTab> {
  static const int _pageSize = 60;
  static const List<String> _sortModes = [
    'latest',
    'oldest',
    'a-z',
    'z-a',
    'artist-asc',
    'artist-desc',
    'album-asc',
    'album-desc',
    'size-desc',
    'size-asc',
  ];

  late int _segment;
  final ScrollController _downloadedScrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _searchDebounce;

  String _searchQuery = '';
  String _sortMode = 'latest';
  List<DownloadHistoryItem> _downloadedItems = const [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  Object? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _segment =
        ShellNavigationService.consumeRequestedDownloadsSegment() ??
        widget.initialSegment ??
        0;
    ShellNavigationService.downloadsSegmentRequests.addListener(
      _onSegmentRequested,
    );
    _downloadedScrollController.addListener(_onDownloadedScroll);
    unawaited(_loadDownloaded(reset: true));
  }

  @override
  void didUpdateWidget(DownloadsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isTabActive && !oldWidget.isTabActive) {
      final requested = ShellNavigationService.consumeRequestedDownloadsSegment();
      if (requested != null && requested != _segment) {
        setState(() => _segment = requested);
      } else if (_segment == 0 && _downloadedItems.isEmpty && !_isLoading) {
        unawaited(_loadDownloaded(reset: true));
      }
    }
  }

  @override
  void dispose() {
    ShellNavigationService.downloadsSegmentRequests.removeListener(
      _onSegmentRequested,
    );
    _searchDebounce?.cancel();
    _downloadedScrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSegmentRequested() {
    final requested = ShellNavigationService.consumeRequestedDownloadsSegment();
    if (!mounted || requested == null || requested == _segment) return;
    setState(() => _segment = requested);
  }

  void _selectSegment(int segment) {
    if (segment == _segment) return;
    HapticFeedback.selectionClick();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _segment = segment);
    if (segment == 0 && _downloadedItems.isEmpty && !_isLoading) {
      unawaited(_loadDownloaded(reset: true));
    }
  }

  void _onDownloadedScroll() {
    if (!_downloadedScrollController.hasClients ||
        _isLoading ||
        _isLoadingMore ||
        !_hasMore) {
      return;
    }
    final position = _downloadedScrollController.position;
    if (position.pixels >= position.maxScrollExtent - 360) {
      unawaited(_loadDownloaded(reset: false));
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      final normalized = value.trim();
      if (normalized == _searchQuery) return;
      setState(() => _searchQuery = normalized);
      unawaited(_loadDownloaded(reset: true));
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    if (_searchQuery.isEmpty) return;
    setState(() => _searchQuery = '');
    unawaited(_loadDownloaded(reset: true));
  }

  List<DownloadHistoryItem> _filterAndSortInMemory(
    List<DownloadHistoryItem> items,
  ) {
    final query = _searchQuery.toLowerCase();
    final filtered = query.isEmpty
        ? List<DownloadHistoryItem>.of(items)
        : items
              .where(
                (item) =>
                    item.trackName.toLowerCase().contains(query) ||
                    item.artistName.toLowerCase().contains(query) ||
                    item.albumName.toLowerCase().contains(query),
              )
              .toList(growable: true);

    filtered.sort((a, b) {
      return switch (_sortMode) {
        'oldest' => a.downloadedAt.compareTo(b.downloadedAt),
        'a-z' => a.trackName.toLowerCase().compareTo(b.trackName.toLowerCase()),
        'z-a' => b.trackName.toLowerCase().compareTo(a.trackName.toLowerCase()),
        'artist-asc' => a.artistName.toLowerCase().compareTo(
          b.artistName.toLowerCase(),
        ),
        'artist-desc' => b.artistName.toLowerCase().compareTo(
          a.artistName.toLowerCase(),
        ),
        'album-asc' => a.albumName.toLowerCase().compareTo(
          b.albumName.toLowerCase(),
        ),
        'album-desc' => b.albumName.toLowerCase().compareTo(
          a.albumName.toLowerCase(),
        ),
        _ => b.downloadedAt.compareTo(a.downloadedAt),
      };
    });
    return filtered;
  }

  Future<({List<DownloadHistoryItem> items, bool hasMore})>
  _defaultLoadDownloaded({
    required String query,
    required String sortMode,
    required int limit,
    required int offset,
  }) async {
    final page = await LibraryDatabase.instance.getQueueTrackPageResult(
      QueueLibraryDbQuery(
        limit: limit,
        offset: offset,
        filterMode: 'all',
        searchQuery: query,
        source: 'downloaded',
        sortMode: sortMode,
        includeLocal: false,
      ),
    );
    final items = <DownloadHistoryItem>[
      for (final row in page.rows)
        if ((row['source'] as String? ?? '') == 'downloaded')
          DownloadHistoryItem.fromJson(
            Map<String, dynamic>.from(row['item'] as Map),
          ),
    ];
    return (items: items, hasMore: items.length >= limit);
  }

  Future<void> _loadDownloaded({required bool reset}) async {
    if (!reset && (_isLoadingMore || !_hasMore)) return;
    final requestId = ++_requestId;
    final offset = reset ? 0 : _downloadedItems.length;
    setState(() {
      _error = null;
      if (reset) {
        _isLoading = true;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      final loader = widget.downloadedLoader ?? _defaultLoadDownloaded;
      final page = await loader(
        query: _searchQuery,
        sortMode: _sortMode,
        limit: _pageSize,
        offset: offset,
      );
      if (!mounted || requestId != _requestId) return;

      var nextItems = page.items;
      var hasMore = page.hasMore;
      if (widget.downloadedLoader == null &&
          reset &&
          nextItems.isEmpty &&
          ref.read(downloadHistoryProvider).items.isNotEmpty) {
        nextItems = _filterAndSortInMemory(
          ref.read(downloadHistoryProvider).items,
        );
        hasMore = false;
      }

      setState(() {
        _downloadedItems = reset
            ? nextItems
            : [..._downloadedItems, ...nextItems];
        _hasMore = hasMore;
        _isLoading = false;
        _isLoadingMore = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      final fallbackItems = ref.read(downloadHistoryProvider).items;
      if (widget.downloadedLoader == null &&
          reset &&
          fallbackItems.isNotEmpty) {
        setState(() {
          _downloadedItems = _filterAndSortInMemory(fallbackItems);
          _hasMore = false;
          _isLoading = false;
          _isLoadingMore = false;
          _error = null;
        });
        return;
      }
      setState(() {
        _error = error;
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  String _sortLabel(BuildContext context, String mode) {
    final l10n = context.l10n;
    return switch (mode) {
      'oldest' => l10n.libraryFilterSortOldest,
      'size-desc' => l10n.libraryFilterSortSizeLargest,
      'size-asc' => l10n.libraryFilterSortSizeSmallest,
      'a-z' => l10n.searchSortTitleAZ,
      'z-a' => l10n.searchSortTitleZA,
      'artist-asc' => l10n.searchSortArtistAZ,
      'artist-desc' => l10n.searchSortArtistZA,
      'album-asc' => l10n.libraryFilterSortAlbumAsc,
      'album-desc' => l10n.libraryFilterSortAlbumDesc,
      _ => l10n.libraryFilterSortLatest,
    };
  }

  IconData _sortIcon(String mode) {
    return switch (mode) {
      'a-z' || 'z-a' => Icons.sort_by_alpha,
      'artist-asc' || 'artist-desc' => Icons.person_outline,
      'album-asc' || 'album-desc' => Icons.album_outlined,
      'size-desc' || 'size-asc' => Icons.storage_outlined,
      _ => Icons.schedule,
    };
  }

  Future<void> _chooseSort(BuildContext buttonContext) async {
    final selected = await (_chooseSortFromMenu(buttonContext) ??
        showAppBottomSheet<String>(
          context: context,
          title: context.l10n.libraryFilterSort,
          builder: (ctx) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final mode in _sortModes)
                  ListTile(
                    leading: Icon(_sortIcon(mode)),
                    title: Text(_sortLabel(ctx, mode)),
                    selected: _sortMode == mode,
                    selectedColor: Theme.of(ctx).colorScheme.onSurface,
                    trailing: _sortMode == mode
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.of(ctx).pop(mode),
                  ),
              ],
            ),
          ),
        ));
    if (!mounted || selected == null || selected == _sortMode) return;
    setState(() => _sortMode = selected);
    await _loadDownloaded(reset: true);
  }

  Future<String?>? _chooseSortFromMenu(BuildContext buttonContext) {
    final position = isDesktopPlatform
        ? contextMenuPositionBelow(buttonContext)
        : null;
    if (position == null) return null;
    final chosen = Completer<String?>();
    showContextMenu(
      buttonContext,
      position: position,
      groups: [
        [
          for (final mode in _sortModes)
            ContextMenuAction(
              icon: _sortIcon(mode),
              label: _sortLabel(buttonContext, mode),
              checked: mode == _sortMode,
              onSelected: () => chosen.complete(mode),
            ),
        ],
      ],
    ).whenComplete(() {
      if (!chosen.isCompleted) chosen.complete(null);
    });
    return chosen.future;
  }

  Future<void> _playItem(DownloadHistoryItem item) async {
    if (widget.onPlayDownloaded != null) {
      await widget.onPlayDownloaded!(item);
      return;
    }
    final cleanPath = DownloadedEmbeddedCoverResolver.cleanFilePath(
      item.filePath,
    );
    try {
      await ref
          .read(playbackProvider.notifier)
          .playLocalPath(
            path: cleanPath,
            title: item.trackName,
            artist: item.artistName,
            album: item.albumName,
            coverUrl: item.coverUrl ?? '',
            duration: item.duration != null && item.duration! > 0
                ? Duration(seconds: item.duration!)
                : null,
            bitDepth: item.bitDepth,
            sampleRate: item.sampleRate,
            bitrate: item.bitrate,
            format:
                item.format ??
                audioFormatForPath(cleanPath, fileName: item.safFileName),
            explicit: item.explicit,
          );
    } catch (e) {
      if (mounted) showCannotOpenFileSnackBar(context, e);
    }
  }

  Future<void> _deleteItem(DownloadHistoryItem item) async {
    if (widget.onDeleteDownloaded != null) {
      final confirmed = await showAppDialog<bool>(
        context: context,
        builder: (ctx) => AppAlertDialog(
          title: Text(context.l10n.dialogDeleteSelectedTitle),
          content: Text(context.l10n.dialogDeleteSelectedMessage(1)),
          actions: [
            AppDialogAction(
              isDefault: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.dialogCancel),
            ),
            AppDialogAction(
              filled: true,
              isDestructive: true,
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
              ),
              child: Text(context.l10n.dialogDelete),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await widget.onDeleteDownloaded!(item);
      if (mounted) {
        await _loadDownloaded(reset: true);
      }
      return;
    }

    await deleteLibraryTracks(
      context,
      ref,
      [UnifiedLibraryItem.fromDownloadHistory(item)],
      isActive: () => mounted,
      onComplete: () => unawaited(_loadDownloaded(reset: true)),
    );
  }

  List<Widget> _buildHeaderSlivers(
    BuildContext context, {
    required int activeDownloadCount,
  }) {
    final inset = 16 + wideListInset(context);
    return [
      AppSliverHeader.tabRoot(
        alignToContent: true,
        title: context.l10n.libraryDownloads,
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(inset, 4, inset, 8),
          child: _DownloadsSegmentControl(
            selectedSegment: _segment,
            activeDownloadCount: activeDownloadCount,
            onSelected: _selectSegment,
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final activeDownloadCount = ref.watch(
      downloadQueueLookupProvider.select((s) => s.notCompletedItemIds.length),
    );
    ref.listen<int>(
      downloadHistoryProvider.select((s) => s.loadedIndexVersion),
      (previous, next) {
        if (previous == null || previous == next) return;
        unawaited(_loadDownloaded(reset: true));
      },
    );

    final headerSlivers = _buildHeaderSlivers(
      context,
      activeDownloadCount: activeDownloadCount,
    );

    if (_segment == 1) {
      return QueueTab(
        key: const ValueKey('downloads-queue-view'),
        librarySection: 'downloads',
        isTabActive: widget.isTabActive,
        downloadsHeaderSlivers: headerSlivers,
      );
    }

    final currentTrack = ref.watch(
      currentMediaItemProvider.select((s) => s.value),
    );
    final isPlaying = ref.watch(
      playbackStateProvider.select((s) => s.value?.playing ?? false),
    );
    final qualityLabelMode = ref.watch(
      settingsProvider.select((s) => s.libraryQualityLabelMode),
    );
    final inset = 16 + wideListInset(context);

    return CustomScrollView(
      key: const ValueKey('downloads-downloaded-view'),
      controller: _downloadedScrollController,
      slivers: [
        ...headerSlivers,
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(inset, 4, inset, 8),
            child: Row(
              children: [
                Expanded(
                  child: AppSearchField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    hintText: context.l10n.downloadsSearchHint,
                    clearTooltip: context.l10n.dialogClear,
                    samplesBackdrop: false,
                    onChanged: _onSearchChanged,
                    onClear: _clearSearch,
                  ),
                ),
                const SizedBox(width: 8),
                Builder(
                  builder: (buttonContext) => AppIconButton(
                    key: const ValueKey('downloads-sort-button'),
                    tooltip: context.l10n.searchSortTitle,
                    icon: Icon(
                      context.isSpotiFLAC
                          ? CupertinoIcons.arrow_up_arrow_down
                          : Icons.sort,
                    ),
                    onPressed: () => _chooseSort(buttonContext),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isLoading && _downloadedItems.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: inset),
              child: const TrackListSkeleton(showCoverHeader: false),
            ),
          )
        else if (_error != null && _downloadedItems.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: inset),
              child: Center(
                child: ErrorCard(
                  error: _error.toString(),
                  colorScheme: Theme.of(context).colorScheme,
                  onRetry: () => _loadDownloaded(reset: true),
                ),
              ),
            ),
          )
        else if (_downloadedItems.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _searchQuery.isNotEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: context.l10n.downloadsEmptySearchTitle,
                    message: context.l10n.downloadsEmptySearchSubtitle,
                    action: ExpressiveButton(
                      onPressed: _clearSearch,
                      child: Text(context.l10n.dialogClear),
                    ),
                  )
                : EmptyState(
                    icon: Icons.download_done_rounded,
                    title: context.l10n.downloadsEmptyDownloadedTitle,
                    message: context.l10n.downloadsEmptyDownloadedSubtitle,
                    action: ExpressiveButton(
                      onPressed: ShellNavigationService.requestSearch,
                      icon: const Icon(Icons.search),
                      child: Text(context.l10n.navHome),
                    ),
                  ),
          )
        else ...[
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: wideListInset(context)),
            sliver: SliverList.builder(
              itemCount: _downloadedItems.length,
              itemBuilder: (context, index) {
                final item = _downloadedItems[index];
                final cleanPath = DownloadedEmbeddedCoverResolver.cleanFilePath(
                  item.filePath,
                );
                final isCurrent =
                    currentTrack?.id == item.id ||
                    currentTrack?.id == cleanPath ||
                    (currentTrack?.extras?['filePath'] as String?) == cleanPath;
                final downloadedQualityMode =
                    qualityLabelMode ==
                        AppSettings.libraryQualityLabelBitDepthOnly
                    ? AppSettings.libraryQualityLabelBitDepth
                    : qualityLabelMode;
                final fallbackFormat = normalizeAudioFormatValue(
                  item.format ??
                      audioFormatForPath(cleanPath, fileName: item.safFileName),
                )?.toUpperCase();
                final qualityBadge =
                    buildLibraryAudioQualityLabel(
                      mode: downloadedQualityMode,
                      format: item.format,
                      filePath: cleanPath,
                      fileName: item.safFileName,
                      bitrateKbps: item.bitrate,
                      bitDepth: item.bitDepth,
                      sampleRate: item.sampleRate,
                      storedQuality: item.quality,
                    ) ??
                    buildLibraryAudioQualityLabel(
                      mode: qualityLabelMode,
                      format: item.format,
                      filePath: cleanPath,
                      fileName: item.safFileName,
                      bitrateKbps: item.bitrate,
                      bitDepth: item.bitDepth,
                      sampleRate: item.sampleRate,
                      storedQuality: item.quality,
                    ) ??
                    fallbackFormat;
                return TrackCardSegment.at(
                  key: ValueKey('downloaded-item-${item.id}'),
                  index: index,
                  count: _downloadedItems.length,
                  child: TrackCard(
                    leadingArtwork: true,
                    isCurrent: isCurrent,
                    isPlaying: isCurrent && isPlaying,
                    leading: _DownloadedArtwork(item: item),
                    title: item.trackName,
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${item.artistName} - ${item.albumName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.isSpotiFLAC
                              ? AppleMusicTypography.footnote(context).copyWith(
                                  color: context.appleColors.secondaryLabel,
                                )
                              : Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                        ),
                        if (qualityBadge != null &&
                            qualityBadge.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: _DownloadedQualityChip(
                              label: qualityBadge,
                              highlighted: shouldHighlightAudioQualityBadge(
                                qualityBadge,
                              ),
                            ),
                          ),
                      ],
                    ),
                    onTap: () => _playItem(item),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIconButton(
                          tooltip: context.l10n.a11yPlayTrackByArtist(
                            item.trackName,
                            item.artistName,
                          ),
                          icon: Icon(
                            context.isSpotiFLAC
                                ? CupertinoIcons.play_fill
                                : Icons.play_arrow_rounded,
                            size: 20,
                          ),
                          onPressed: () => _playItem(item),
                        ),
                        AppIconButton(
                          key: ValueKey('downloaded-delete-${item.id}'),
                          tooltip: context.l10n.dialogDelete,
                          icon: Icon(
                            context.isSpotiFLAC
                                ? CupertinoIcons.trash
                                : Icons.delete_outline,
                            size: 20,
                            color: context.isSpotiFLAC
                                ? context.appleColors.destructive
                                : Theme.of(context).colorScheme.error,
                          ),
                          onPressed: () => _deleteItem(item),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
        const NavBarSliverSpacer(),
      ],
    );
  }
}

class _DownloadsSegmentControl extends StatelessWidget {
  const _DownloadsSegmentControl({
    required this.selectedSegment,
    required this.activeDownloadCount,
    required this.onSelected,
  });

  final int selectedSegment;
  final int activeDownloadCount;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final downloadingLabel = activeDownloadCount > 0
        ? '${l10n.downloadsTabDownloading} ($activeDownloadCount)'
        : l10n.downloadsTabDownloading;

    if (!context.isSpotiFLAC) {
      return SizedBox(
        width: double.infinity,
        child: SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment<int>(
              value: 0,
              label: Text(l10n.downloadsTabDownloaded),
            ),
            ButtonSegment<int>(value: 1, label: Text(downloadingLabel)),
          ],
          selected: {selectedSegment},
          onSelectionChanged: (selection) {
            if (selection.isNotEmpty) onSelected(selection.first);
          },
        ),
      );
    }

    final apple = context.appleColors;
    final motion = AppMotion.appleSnappy(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final thumbColor = isDark
        ? apple.tertiarySystemBackground
        : apple.systemBackground;

    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: ShapeDecoration(
        color: apple.tertiarySystemFill,
        shape: const StadiumBorder(),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / 2;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: motion.duration,
                curve: motion.curve,
                left: selectedSegment == 0 ? 0 : segmentWidth,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: thumbColor,
                    shape: const StadiumBorder(),
                    shadows: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.35 : 0.10,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _SpotiFLACSegmentButton(
                      key: const ValueKey('downloads-segment-downloaded'),
                      label: l10n.downloadsTabDownloaded,
                      selected: selectedSegment == 0,
                      onTap: () => onSelected(0),
                    ),
                  ),
                  Expanded(
                    child: _SpotiFLACSegmentButton(
                      key: const ValueKey('downloads-segment-downloading'),
                      label: downloadingLabel,
                      selected: selectedSegment == 1,
                      onTap: () => onSelected(1),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SpotiFLACSegmentButton extends StatelessWidget {
  const _SpotiFLACSegmentButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppleMusicTypography.subhead(context).copyWith(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? apple.label : apple.secondaryLabel,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _DownloadedArtwork extends StatelessWidget {
  const _DownloadedArtwork({required this.item});

  final DownloadHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final cleanPath = DownloadedEmbeddedCoverResolver.cleanFilePath(
      item.filePath,
    );
    final embeddedCoverPath = DownloadedEmbeddedCoverResolver.resolve(
      cleanPath,
    );
    final radius = context.tokens.radiusThumb;

    Widget fallback() => Container(
      width: 48,
      height: 48,
      decoration: ShapeDecoration(
        color: context.isSpotiFLAC
            ? context.appleColors.secondarySystemBackground
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      child: AppIcon.adaptive(
        Icons.music_note_rounded,
        size: 22,
        color: context.isSpotiFLAC
            ? context.appleColors.secondaryLabel
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );

    if (embeddedCoverPath != null) {
      return ClipRSuperellipse(
        borderRadius: BorderRadius.circular(radius),
        child: Image.file(
          File(embeddedCoverPath),
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          cacheWidth: 144,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => fallback(),
        ),
      );
    }

    if (item.coverUrl != null && item.coverUrl!.isNotEmpty) {
      return CachedCoverImage(
        imageUrl: item.coverUrl!,
        width: 48,
        height: 48,
        memCacheWidth: 144,
        borderRadius: BorderRadius.circular(radius),
        placeholder: (_, _) => fallback(),
        errorWidget: (_, _, _) => fallback(),
      );
    }

    return fallback();
  }
}

class _DownloadedQualityChip extends StatelessWidget {
  const _DownloadedQualityChip({
    required this.label,
    required this.highlighted,
  });

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final spotiflac = context.isSpotiFLAC;
    final apple = context.appleColors;
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = spotiflac
        ? (highlighted ? apple.accentPrimary : apple.secondaryLabel)
        : (highlighted
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant);
    final background = spotiflac
        ? apple.tertiarySystemFill
        : (highlighted
              ? colorScheme.primaryContainer.withValues(alpha: 0.7)
              : colorScheme.surfaceContainerHighest);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: ShapeDecoration(
        color: background,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(context.tokens.radiusBadge),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style:
            (spotiflac
                    ? AppleMusicTypography.caption2(context)
                    : Theme.of(context).textTheme.labelSmall)
                ?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
      ),
    );
  }
}
