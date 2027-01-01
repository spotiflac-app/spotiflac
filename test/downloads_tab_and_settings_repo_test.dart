import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotiflac/l10n/l10n.dart';
import 'package:spotiflac/models/download_item.dart';
import 'package:spotiflac/models/track.dart';
import 'package:spotiflac/providers/download_queue_provider.dart';
import 'package:spotiflac/providers/music_player_provider.dart';
import 'package:spotiflac/providers/repo_provider.dart';
import 'package:spotiflac/providers/user_profile_provider.dart';
import 'package:spotiflac/screens/downloads_tab.dart';
import 'package:spotiflac/screens/repo_tab.dart';
import 'package:spotiflac/screens/settings/settings_tab.dart';
import 'package:spotiflac/services/shell_navigation_service.dart';
import 'package:spotiflac/services/user_profile_store.dart';
import 'package:spotiflac/theme/app_theme.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';
import 'package:spotiflac/widgets/profile_avatar.dart';

class _Repo extends RepoNotifier {
  _Repo(this._state);

  final RepoState _state;

  @override
  RepoState build() => _state;

  @override
  Future<void> initialize(String cacheDir) async {}

  @override
  Future<void> refresh({bool forceRefresh = false}) async {}
}

class _Queue extends DownloadQueueNotifier {
  _Queue(this._initial);

  final DownloadQueueState _initial;
  int togglePauseCalls = 0;
  final cancelledIds = <String>[];
  final retriedIds = <String>[];

  @override
  DownloadQueueState build() => _initial;

  @override
  void togglePause() {
    togglePauseCalls++;
    state = state.copyWith(isPaused: !state.isPaused);
  }

  @override
  void cancelItem(String id) {
    cancelledIds.add(id);
  }

  @override
  Future<void> retryItem(String id) async {
    retriedIds.add(id);
  }
}

class _History extends DownloadHistoryNotifier {
  @override
  DownloadHistoryState build() => DownloadHistoryState();
}

DownloadHistoryItem _historyItem(
  int index, {
  String? artist,
  String? album,
  DateTime? downloadedAt,
  int? bitDepth,
  int? sampleRate,
  String? format,
}) => DownloadHistoryItem(
  id: 'dl-$index',
  trackName: 'Song $index',
  artistName: artist ?? 'Artist $index',
  albumName: album ?? 'Album $index',
  filePath: '/music/song-$index.flac',
  service: 'example',
  downloadedAt: downloadedAt ?? DateTime(2026, 1, 1 + index),
  bitDepth: bitDepth,
  sampleRate: sampleRate,
  format: format,
);

DownloadItem _queueItem(
  String id,
  DownloadStatus status, {
  double progress = 0.4,
}) => DownloadItem(
  id: id,
  service: 'example',
  status: status,
  progress: progress,
  createdAt: DateTime(2026),
  track: Track(
    id: id,
    name: 'Queued $id',
    artistName: 'Queue Artist',
    albumName: 'Queue Album',
    duration: 180,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'HomeProfileButton shows Repo updates badge and requests Settings tab',
    (tester) async {
      final owner = Object();
      ShellTab? requested;
      ShellNavigationService.registerTabSelectionHandler(
        owner: owner,
        handler: (tab) => requested = tab,
      );
      addTearDown(
        () => ShellNavigationService.unregisterTabSelectionHandler(owner),
      );

      final container = ProviderContainer(
        overrides: [
          userProfileProvider.overrideWith(
            () => _TestProfileNotifier(const UserProfile(name: 'Listener')),
          ),
          repoProvider.overrideWith(
            () => _Repo(
              const RepoState(
                extensions: [
                  RepoExtension(
                    id: 'ext-1',
                    name: 'ext-one',
                    displayName: 'Ext One',
                    description: 'Test',
                    version: '2.0.0',
                    category: RepoCategory.download,
                    downloadUrl: 'https://example.com/ext.zip',
                    updatedAt: '2026-01-01',
                    isInstalled: true,
                    installedVersion: '1.0.0',
                    hasUpdate: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: HomeProfileButton()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);
      await tester.tap(find.byTooltip('Settings'));
      expect(requested, ShellTab.settings);
    },
  );

  testWidgets(
    'Settings exposes Extension Repo with update badge and navigates back',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          userProfileProvider.overrideWith(
            () => _TestProfileNotifier(const UserProfile(name: 'Listener')),
          ),
          repoProvider.overrideWith(
            () => _Repo(
              const RepoState(
                registryUrl: 'https://example.com/repo.json',
                extensions: [
                  RepoExtension(
                    id: 'ext-1',
                    name: 'sample-ext',
                    displayName: 'Sample Extension',
                    description: 'Adds downloads',
                    version: '2.0.0',
                    category: RepoCategory.download,
                    downloadUrl: 'https://example.com/ext.zip',
                    updatedAt: '2026-01-01',
                    isInstalled: true,
                    installedVersion: '1.0.0',
                    hasUpdate: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: SpotiFLACTheme.build(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: SettingsTab(asPage: true)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Extension Repo'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);

      await tester.tap(find.text('Extension Repo'));
      await tester.pumpAndSettle();

      expect(find.byType(RepoTab), findsOneWidget);
      expect(find.text('Sample Extension'), findsOneWidget);
    },
  );

  for (final spotiflac in [true, false]) {
    testWidgets(
      'DownloadsTab Downloaded segment supports loading, error+retry, search, sort, play, and delete confirmation (spotiflac=$spotiflac)',
      (tester) async {
        final completer =
            Completer<({List<DownloadHistoryItem> items, bool hasMore})>();
        final initialItems = [
          _historyItem(
            1,
            artist: 'Zed',
            downloadedAt: DateTime(2026, 1, 2),
            bitDepth: 24,
            sampleRate: 96000,
            format: 'flac',
          ),
          _historyItem(2, artist: 'Amy', downloadedAt: DateTime(2026, 1, 3)),
        ];
        var shouldFail = true;
        final played = <DownloadHistoryItem>[];
        final deleted = <DownloadHistoryItem>[];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              downloadHistoryProvider.overrideWith(_History.new),
              downloadQueueProvider.overrideWith(
                () => _Queue(const DownloadQueueState()),
              ),
              currentMediaItemProvider.overrideWithBuild(
                (ref, notifier) => Stream<MediaItem?>.value(null),
              ),
              playbackStateProvider.overrideWith(
                (ref) => const Stream.empty(),
              ),
            ],
            child: MaterialApp(
              theme: spotiflac
                  ? SpotiFLACTheme.build(Brightness.light)
                  : AppTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: DownloadsTab(
                  onPlayDownloaded: (item) async => played.add(item),
                  onDeleteDownloaded: (item) async {
                    deleted.add(item);
                    initialItems.removeWhere((e) => e.id == item.id);
                  },
                  downloadedLoader: ({
                    required query,
                    required sortMode,
                    required limit,
                    required offset,
                  }) {
                    if (!completer.isCompleted) {
                      return completer.future;
                    }
                    if (shouldFail) {
                      return Future.error(Exception('disk read failed'));
                    }
                    final q = query.toLowerCase();
                    final list = initialItems
                        .where(
                          (item) =>
                              q.isEmpty ||
                              item.trackName.toLowerCase().contains(q) ||
                              item.artistName.toLowerCase().contains(q),
                        )
                        .toList();
                    if (sortMode == 'a-z') {
                      list.sort((a, b) => a.trackName.compareTo(b.trackName));
                    } else if (sortMode == 'z-a') {
                      list.sort((a, b) => b.trackName.compareTo(a.trackName));
                    }
                    return Future.value((items: list, hasMore: false));
                  },
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        expect(find.byKey(const ValueKey('downloads-sort-button')), findsOneWidget);

        // Fail initial load to test error + Retry state.
        completer.completeError(Exception('initial failure'));
        await tester.pumpAndSettle();
        expect(find.text('Retry'), findsOneWidget);

        shouldFail = false;
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text('Song 1'), findsOneWidget);
        expect(find.text('Song 2'), findsOneWidget);
        expect(find.text('24-bit/96kHz'), findsOneWidget);

        // Play action.
        await tester.tap(find.text('Song 1'));
        await tester.pumpAndSettle();
        expect(played.map((e) => e.id), ['dl-1']);

        // Search + empty search state + Clear button.
        await tester.enterText(find.byType(TextField), 'MissingTrack');
        await tester.pump(const Duration(milliseconds: 260));
        await tester.pumpAndSettle();
        expect(find.text('No matching downloads'), findsOneWidget);
        await tester.tap(find.text('Clear'));
        await tester.pumpAndSettle();
        expect(find.text('Song 1'), findsOneWidget);

        // Sort sheet opens and applies sort.
        await tester.tap(find.byKey(const ValueKey('downloads-sort-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Title (Z-A)'));
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('Song 2')).dy,
          lessThan(tester.getTopLeft(find.text('Song 1')).dy),
        );

        // Delete opens confirmation: Cancel keeps item, Delete removes item.
        await tester.tap(find.byKey(const ValueKey('downloaded-delete-dl-1')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(deleted, isEmpty);
        expect(find.text('Song 1'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('downloaded-delete-dl-1')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(deleted.map((e) => e.id), ['dl-1']);
        expect(find.text('Song 1'), findsNothing);
        expect(find.text('Song 2'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'DownloadsTab Downloading segment shows queue actions and responds to segment requests',
    (tester) async {
      final queueItems = [
        _queueItem('active-1', DownloadStatus.downloading, progress: 0.5),
        _queueItem('failed-1', DownloadStatus.failed, progress: 0.0),
      ];
      final queueNotifier = _Queue(
        DownloadQueueState(
          items: queueItems,
          lookup: DownloadQueueLookup.fromItems(queueItems),
          isProcessing: false,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            downloadHistoryProvider.overrideWith(_History.new),
            downloadQueueProvider.overrideWith(() => queueNotifier),
          ],
          child: MaterialApp(
            theme: SpotiFLACTheme.build(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: DownloadsTab(
                downloadedLoader: ({
                  required query,
                  required sortMode,
                  required limit,
                  required offset,
                }) async => (items: <DownloadHistoryItem>[], hasMore: false),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Empty state on Downloaded segment.
      expect(find.text('No downloaded files yet'), findsOneWidget);

      // Programmatic segment request jumps to Downloading segment.
      ShellNavigationService.requestDownloads(segment: 1);
      await tester.pumpAndSettle();

      expect(find.text('Queued active-1'), findsOneWidget);
      expect(find.text('Queued failed-1'), findsOneWidget);

      // Pause, Retry failed, and Cancel active item actions call queue notifier.
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(queueNotifier.togglePauseCalls, 1);

      await tester.tap(find.byTooltip('Stop'));
      await tester.pumpAndSettle();
      expect(queueNotifier.cancelledIds, ['active-1']);

      await tester.tap(find.byTooltip('Retry'));
      await tester.pumpAndSettle();
      expect(queueNotifier.retriedIds, ['failed-1']);
    },
  );

  test('RepoExtension allows extensions requiring app version 5.6.0', () {
    const ext = RepoExtension(
      id: 'amazon',
      name: 'amazon',
      displayName: 'Amazon Music',
      description: 'Amazon',
      version: '2.3.30',
      category: RepoCategory.download,
      downloadUrl: 'https://example.com/amzn.sflx',
      updatedAt: '2026-12-30',
      minAppVersion: '5.6.0',
    );
    expect(ext.requiresNewerApp, isFalse);
  });
}

class _TestProfileNotifier extends UserProfileNotifier {
  _TestProfileNotifier(this._profile);

  final UserProfile _profile;

  @override
  Future<UserProfile> build() async => _profile;
}
