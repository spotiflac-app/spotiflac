part of 'track_metadata_screen.dart';

extension _TrackMetadataSpotiFLAC on _TrackMetadataScreenState {
  Widget _buildSpotiFLACPage(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final artwork = resolveMetadataArtworkSource(
      embeddedCoverPath:
          _embeddedCoverPreviewPath ??
          DownloadedEmbeddedCoverResolver.resolve(_filePath),
      localCoverPath: _localCoverPath,
      remoteCoverUrl: _coverUrl,
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: _handleHorizontalDragEnd,
      child: Scaffold(
        body: CustomScrollView(
          controller: scrollController,
          slivers: [
            SliverAppBar(
              pinned: true,
              centerTitle: true,
              title: Text(context.l10n.trackMetadata),
              leadingWidth: 64,
              leading: Padding(
                padding: const EdgeInsetsDirectional.only(start: 16),
                child: HeaderCircleButton(
                  icon: CupertinoIcons.back,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: _popWithMetadataResult,
                ),
              ),
              actionsPadding: const EdgeInsetsDirectional.only(end: 16),
              actions: [
                Builder(
                  builder: (buttonContext) => HeaderCircleButton(
                    icon: CupertinoIcons.ellipsis,
                    tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                    onPressed: () => _showOptionsMenu(
                      context,
                      ref,
                      scheme,
                      anchor: spotiflacMenuAnchor(buttonContext),
                    ),
                  ),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: adaptiveContentMaxWidth(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Hero(
                                tag: _coverHeroTag,
                                child: ClipRSuperellipse(
                                  borderRadius: BorderRadius.circular(
                                    context.tokens.radiusCard,
                                  ),
                                  child: PlayerArtwork(
                                    artUri: artwork,
                                    colorScheme: scheme,
                                    iconSize: 80,
                                    cacheWidth:
                                        (320 *
                                                MediaQuery.devicePixelRatioOf(
                                                  context,
                                                ))
                                            .round()
                                            .clamp(320, 1280),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ExplicitTrackTitle(
                          title: trackName,
                          explicit: isExplicit,
                          style: AppleMusicTypography.title2(
                            context,
                          ).copyWith(color: context.appleColors.label),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          artistName,
                          textAlign: TextAlign.center,
                          style: AppleMusicTypography.headline(
                            context,
                          ).copyWith(color: context.appleColors.accentPrimary),
                        ),
                        if (albumName.trim().isNotEmpty)
                          Text(
                            albumName,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppleMusicTypography.subhead(context)
                                .copyWith(
                                  color: context.appleColors.secondaryLabel,
                                ),
                          ),
                        const SizedBox(height: 12),
                        // Centered under the title; desktop detail headers
                        // start the row at the leading edge instead.
                        Center(
                          child: HeaderMetaRow(
                            items: _headerMetadataItems(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Music sizes its header buttons to the title column
                        // rather than the window.
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: _buildActionButtons(
                              context,
                              ref,
                              scheme,
                              _fileExists,
                            ),
                          ),
                        ),
                        if (_fileAccessMessage(context) case final message?)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              message,
                              style: AppleMusicTypography.subhead(context)
                                  .copyWith(
                                    color: context.appleColors.destructive,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: _trackMetadataContentMaxWidth(
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  child: _buildAnimatedTrackContent(context, ref, scheme),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(height: context.navBarBottomInset),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metadataSectionSurface(
    BuildContext context,
    ColorScheme scheme, {
    required Widget child,
  }) {
    if (context.isSpotiFLAC) {
      return Material(
        color: SpotiFLACTheme.controlFill(context),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        clipBehavior: Clip.antiAlias,
        child: DividerTheme(
          data: DividerTheme.of(
            context,
          ).copyWith(color: SpotiFLACTheme.metadataDividerColor(context)),
          child: child,
        ),
      );
    }
    return Card(
      elevation: 0,
      color: settingsGroupColor(context),
      shape: _sectionCardShape(scheme),
      child: child,
    );
  }
}
