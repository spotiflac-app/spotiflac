# Redesign Execution Phases (`APPLE_MUSIC_DNA.md`)

Restyling roadmap for branch `ui-redesign` targeting Android (`com.spotiflac.app.redesign.debug`), preserving all existing features, Riverpod providers, services, platform channels, and stored setting keys per `.agents/rules/ui-redesign.md`. No new features are added.

Every sub-phase is capped at **8 editable files**. Values marked `[ESTIMATE]` come from `redesign/APPLE_MUSIC_DNA.md` and must be tuned against live phone screenshots (`redesign/before/`) and physical device profiling.

---

## Phase 0: Theme Tokens

### Phase 0A: Core Color, Token, Typography & Motion Foundations (7 files)
- **Goal**: Establish the Apple Music iOS 26/27.2 monochrome + Liquid Glass palette, `InterVariable` type scale, `AppTokens` spacing/radii, `RoundedSuperellipseBorder` helpers, and spring physics inside `lib/theme/`.
- **Files to edit (7)**:
  1. `lib/theme/app_tokens.dart`
  2. `lib/theme/app_theme.dart`
  3. `lib/theme/spotiflac_theme.dart`
  4. `lib/theme/dynamic_color_wrapper.dart`
  5. `lib/theme/app_motion.dart`
  6. `lib/theme/material_expressive.dart`
  7. `pubspec.yaml` (only if adding `phosphoricons_flutter` / `lucide_icons_flutter`; UI packages & font declarations only)
- **Exact DNA values**:
  - **Typography (`InterVariable.ttf`)**: Weights Regular `400` to Bold `700` only (no Light/Thin/Ultralight); tabular figures (`FontFeature.tabularFigures()`) for counters/timestamps. Scale (`size / leading = height`, `[ESTIMATE]` `opsz` & `letterSpacing`):
    - Large Title: `34 / 41` (`1.2059`), Bold `700`, `opsz: 32`, tracking `0.0 to -0.4` `[ESTIMATE]`
    - Title 1: `28 / 34` (`1.2143`), Bold `700`, `opsz: 28`, tracking `0.0 to -0.3` `[ESTIMATE]`
    - Title 2: `22 / 28` (`1.2727`), Bold `700`, `opsz: 22`, tracking `-0.25` `[ESTIMATE]`
    - Title 3: `20 / 25` (`1.2500`), Semibold `600`, `opsz: 20`, tracking `-0.30` `[ESTIMATE]`
    - Headline: `17 / 22` (`1.2941`), Semibold `600`, `opsz: 17`, tracking `-0.35` `[ESTIMATE]`
    - Body: `17 / 22` (`1.2941`), Regular `400`, `opsz: 17`, tracking `-0.35` `[ESTIMATE]`
    - Callout: `16 / 21` (`1.3125`), `opsz: 16`, tracking `-0.25` `[ESTIMATE]`
    - Subhead: `15 / 20` (`1.3333`), `opsz: 15`, tracking `-0.18` `[ESTIMATE]`
    - Footnote: `13 / 18` (`1.3846`), `opsz: 14`, tracking `-0.05` `[ESTIMATE]`
    - Caption 1: `12 / 16` (`1.3333`), `opsz: 14`, tracking `0.00` `[ESTIMATE]`
    - Caption 2 (floor): `11 / 13` (`1.1818`), `opsz: 14`, tracking `+0.05` `[ESTIMATE]`
  - **Colors (iOS 27.2 "Made by Sound" baseline)**:
    - Canvases: `systemBackground` `#FFFFFF` (Light) / `#000000` (Dark Base) / `#1C1C1E` (Dark Elevated); `secondarySystemBackground` `#F2F2F7` (Light) / `#EBEBF0` (Light HC) / `#1C1C1E` (Dark) / `#2C2C2E` (Dark Elev.); `tertiarySystemBackground` `#FFFFFF` / `#2C2C2E` / `#3A3A3C`; `systemGroupedBackground` `#F2F2F7` / `#000000`.
    - Labels: `label` `#000000` / `#FFFFFF`; `secondaryLabel` `rgba(60,60,67,0.60)` / `rgba(235,235,245,0.60)` (HC `0.72` `[ESTIMATE]`); `tertiaryLabel` `rgba(60,60,67,0.30)` / `rgba(235,235,245,0.30)`; `quaternaryLabel` `rgba(60,60,67,0.18)` / `rgba(235,235,245,0.16)`.
    - Fills & Separators: `systemFill` `rgba(120,120,128,0.20)` / `0.36`; `secondarySystemFill` `0.16` / `0.32`; `tertiarySystemFill` `rgba(118,118,128,0.12)` / `0.24`; `separator` `rgba(60,60,67,0.29)` / `rgba(84,84,88,0.60)`; `opaqueSeparator` `#C6C6C8` / `#38383A`; `systemGray` `#8E8E93`.
    - Accents: `accentPrimary (systemBlue)` `#0088FF` (Light) / `#1E6EF4` (Light HC) / `#0091FF` (Dark) / `#5CB8FF` (Dark HC); `favoriteStar (systemYellow)` `#FFCC00` (Light, with badge/stroke or `#B26A00` HC `[ESTIMATE]`) / `#FFD600` (Dark); `destructive (systemRed)` `#FF383C` / `#FF4245`; `success (systemGreen)` `#34C759` / `#30D158`. Optional legacy accent: `#FA243C` / `#FF2D55`.
  - **Tokens & Radii**: `minTouchTarget` `44 pt` (`48 dp` Android recommended `[ESTIMATE]`), `28 pt` absolute floor; `marginScreen` `16` / `20 dp` `[ESTIMATE]`; `gapGrid` `12` / `16 dp` `[ESTIMATE]`; `gapSection` `28-32 dp` `[ESTIMATE]`; `hairlineWidth` `0.5 dp`; `clearanceBottomChrome` `112 dp + bottom inset` `[ESTIMATE]`; `radiusThumbSm` `6-8 dp` `[ESTIMATE]`; `radiusCard` `10-12 dp` `[ESTIMATE]`; `radiusHeroArt` `12-16 dp` `[ESTIMATE]`; `radiusSheet` `24-32 dp` `[ESTIMATE]`; `radiusMenu` `16-20 dp` `[ESTIMATE]`; `radiusCapsule` `height / 2`.
  - **Motion (`SpringDescription.withDurationAndBounce`)**: `.smooth` `(0.50 s, bounce 0.00, k=157.91, c=25.13)`, `.snappy` `(0.50 s, 0.15, k=157.91, c=21.36)`, `.bouncy` `(0.50 s, 0.30, k=157.91, c=17.59)`, `.interactiveSpring` `(0.15 s, 0.14, k=1754.60, c=72.05)`, Micro tap `(0.30 s, 0.10, k=438.65, c=37.70)` `[ESTIMATE]`, Player zoom `(0.45 s, 0.00, k=194.96, c=27.93)` `[ESTIMATE]`. Reduce motion: `180-200 ms` opacity crossfade `[ESTIMATE]`.
- **Behaviour to keep**: Dual `AppThemeStyle.material` and `AppThemeStyle.spotiflac` switching in place below `DynamicColorBuilder`, AMOLED pure-black option, `FadeForwardsPageTransitionsBuilder` on Android (`flutter#152323`), `SpotiFLACSettingsTheme` inset grouped surfaces, `AppTokens.desktop` overrides, `test/design_system_test.dart` (`AppTokens` extension checks).
- **Phone checks**: Toggle Light, Dark, AMOLED, and Material vs SpotiFLAC in Appearance settings; verify `NoSplash.splashFactory`, typography legibility, and zero contrast collapse.

### Phase 0B: Icons, Artwork Palettes & Root Behavior (5 files)
- **Goal**: Map open-source icon pairings (`Icons.*` call sites unchanged), update artwork palette extraction / polarity helpers, and align root `ScrollBehavior` and `TextScaler` behavior.
- **Files to edit (5)**:
  1. `lib/theme/spotiflac_icons.dart`
  2. `lib/theme/material_symbols.dart`
  3. `lib/theme/cover_palette.dart`
  4. `lib/theme/player_artwork_theme.dart`
  5. `lib/app.dart`
- **Exact DNA values**:
  - Icons: Outline (inactive) vs Filled (active tab, transport, Favorite star) via `phosphoricons_flutter` / `material_symbols_icons` (`fill: 0..1`, `weight: 400..600`) or `lucide_icons_flutter`; optical size `22-24 dp` (tabs), `18-22 dp` (actions), `14 dp` (badges) `[ESTIMATE]`.
  - Artwork contrast: Luminance threshold `~0.68` `[ESTIMATE]` for dark/light glyph flip; `isNearGrayscaleCover` (HCT chroma <= 12) neutral fallback; `BouncingScrollPhysics` / Android 12+ `StretchingOverscrollIndicator`.
- **Behaviour to keep**: `spotiflacArrowForward` RTL mirroring, `Icons.*` keys at call sites (`AppIcon` / `context.adaptiveIcon`), `GoRouter` (`/`, `/setup`, `/tutorial`) and deep-link fallback, `PlayerArtworkTheme.debugPalette` test hook.
- **Phone checks**: Verify RTL icon mirroring, scroll physics feel, and album cover color transitions in player & detail headers.

---

## Phase 1: Shared Components

### Phase 1A: Liquid Glass Chrome, Headers, Sheets & Search Fields (8 files)
- **Goal**: Implement Liquid Glass Regular/Clear recipes, scroll-edge frost bands, superellipse clipping, and sheet/dialog/search containers.
- **Files to edit (8)**:
  1. `lib/widgets/spotiflac_chrome.dart`
  2. `lib/widgets/spotiflac_squircle_border.dart`
  3. `lib/widgets/app_sliver_header.dart`
  4. `lib/widgets/app_bottom_sheet.dart`
  5. `lib/widgets/app_alert_dialog.dart`
  6. `lib/widgets/app_snack_bar.dart`
  7. `lib/widgets/scroll_edge_fade.dart`
  8. `lib/widgets/app_search_field.dart`
- **Exact DNA values**:
  - **Liquid Glass Regular**: `BackdropFilter.grouped` blur sigma `24-28` `[ESTIMATE]`, saturation `1.6-1.8x` `[ESTIMATE]`, Light tint `rgba(255,255,255,0.62-0.72)` `[ESTIMATE]`, Dark tint `rgba(38,38,42,0.58-0.68)` `[ESTIMATE]`.
  - **Liquid Glass Clear**: blur sigma `12-16` `[ESTIMATE]`, Light tint `rgba(255,255,255,0.22)` `[ESTIMATE]`, Dark tint `rgba(20,20,24,0.28)` `[ESTIMATE]`, dimming scrim `rgba(0,0,0,0.35)` over bright imagery.
  - **Specular Rim & Shadow**: `1.0-1.25 dp` directional gradient rim `[ESTIMATE]` + `0.5 dp` outer dark hairline `rgba(0,0,0,0.08-0.18)` `[ESTIMATE]` + shadow offset `(0, 8)`, blur `24`, alpha `0.12-0.22` `[ESTIMATE]`.
  - **Scroll-Edge Frost**: `30-48 dp` gradient-masked blur (`alpha 0 -> 1`) under top/bottom chrome `[ESTIMATE]`.
  - **Shapes**: `RoundedSuperellipseBorder` / `ClipRSuperellipse`, sheet top radius `24-32 dp` `[ESTIMATE]`, drag handle `36-40 x 4-5 dp` (`AppSheetHandle` stays exclusively in `app_bottom_sheet.dart`).
- **Behaviour to keep**: `BackdropGroup` pass merging, Reduce Transparency fallback to solid `secondarySystemBackground` + `0.5 dp` hairline, `test/design_system_test.dart` (`expandedTitleScale` only in `app_sliver_header.dart`, `AppSheetHandle` only in `app_bottom_sheet.dart`, modal sheet `maxWidth: 640`).
- **Phone checks**: Scroll long lists under transparent headers and bottom bars; test Reduce Transparency and light/dark glass legibility.

### Phase 1B: Buttons, Inputs & Settings Groups (8 files)
- **Goal**: Restyle buttons to HIG capsule/squircle sizes and `.snappy` / `0.96` press scale without Material ripple splashes, and style inset grouped settings containers.
- **Files to edit (8)**:
  1. `lib/widgets/app_icon.dart`
  2. `lib/widgets/app_icon_button.dart`
  3. `lib/widgets/expressive_button.dart`
  4. `lib/widgets/expressive_button_group.dart`
  5. `lib/widgets/expressive_icon_button.dart`
  6. `lib/widgets/app_action_button.dart`
  7. `lib/widgets/app_switch.dart`
  8. `lib/widgets/settings_group.dart`
- **Exact DNA values**:
  - **Touch targets & heights**: `44 x 44 pt` (`48 x 48 dp` `[ESTIMATE]`) minimum hit box; heights Mini `28 pt`, Small `32 pt`, Regular `44 pt`, Large `52 pt`, XL `64 pt`; spacing `~12 pt` bezeled / `~24 pt` bezel-less; capsule radius `height / 2`.
  - **Press state**: Scale `0.96` `[ESTIMATE]`, immediate press `~60 ms` `[ESTIMATE]`, `.snappy` return (`0.30 s, bounce 0.10` `[ESTIMATE]`), `HapticFeedback.lightImpact()`.
  - **Settings rows**: `~48-52 dp` height `[ESTIMATE]`, `0.5 dp` inset `separator` hairline (`56-68 dp` left inset `[ESTIMATE]`), active switch `systemGreen` (`#34C759` / `#30D158`).
- **Behaviour to keep**: Mandatory `tooltip` on every `IconButton` / `AppIconButton` (`test/design_system_test.dart`), `skipAutofocus` on `M3EButtonGroup`, `SettingsGroup` / `SettingsSegmentedChoice` / `SettingsItem` public APIs.
- **Phone checks**: Tap/hold buttons for scale response and haptics; verify TalkBack announces every icon button tooltip.

### Phase 1C: Form Controls, Progress, Menus & Content Cards (8 files)
- **Goal**: Align text inputs, chips, sliders, anchored menus, loading skeletons, and cards with iOS fills, superellipse radii, and active-drag lens behavior.
- **Files to edit (8)**:
  1. `lib/widgets/app_text_field.dart`
  2. `lib/widgets/app_checkbox.dart`
  3. `lib/widgets/app_choice_chip.dart`
  4. `lib/widgets/app_slider.dart`
  5. `lib/widgets/app_menu_button.dart`
  6. `lib/widgets/app_content_card.dart`
  7. `lib/widgets/app_loading_indicator.dart`
  8. `lib/widgets/app_progress_indicator.dart`
- **Exact DNA values**:
  - Fills: `tertiarySystemFill` / `secondarySystemBackground`; `radiusCard` `10-12 dp` `[ESTIMATE]`, `radiusMenu` `16-20 dp` `[ESTIMATE]`.
  - Sliders: rest track `6-7 dp` `[ESTIMATE]` without permanent knob, active drag `11-13 dp` `[ESTIMATE]` with Clear glass lens.
  - Loading placeholders: `secondarySystemBackground` superellipse skeletons (`1.2-1.5 s` shimmer `[ESTIMATE]`, static under Reduce Motion).
- **Behaviour to keep**: `OverlayEntry(` confined to `app_menu_button.dart` and `selection_bottom_bar.dart`, `materialExpressiveEnabled` gating.
- **Phone checks**: Drag sliders, open anchored popup menus, and verify shimmer stops when Animator Duration Scale = 0.

### Phase 1D: Track Rows, Context Menus, Selection Bars & Detail Headers (8 files)
- **Goal**: Restyle track rows, Liquid Glass long-press/ellipsis context menus, selection action bars, and album/artist detail headers.
- **Files to edit (8)**:
  1. `lib/widgets/track_card.dart`
  2. `lib/widgets/track_list_tile.dart`
  3. `lib/widgets/album_track_tile.dart`
  4. `lib/widgets/spotiflac_context_menu.dart`
  5. `lib/widgets/selection_bottom_bar.dart`
  6. `lib/widgets/selection_action_button.dart`
  7. `lib/widgets/album_detail_header.dart`
  8. `lib/widgets/spotiflac_artist_header.dart`
- **Exact DNA values**:
  - **Album track rows**: `~48-52 dp` height `[ESTIMATE]`, `28 dp` `[ESTIMATE]` tabular track number (`15 pt secondaryLabel` `[ESTIMATE]`) or `audio-lines` indicator, `17 pt` title `[ESTIMATE]`, trailing `ellipsis`, `0.5 dp` inset hairline.
  - **Playlist/queue track rows**: `~56-60 dp` `[ESTIMATE]`, `44-48 dp` thumb (`6-8 dp` superellipse `[ESTIMATE]`), `68 dp` `[ESTIMATE]` hairline inset.
  - **Context menus**: `250-270 dp` wide `[ESTIMATE]`, `16-20 dp` superellipse `[ESTIMATE]`, `Liquid Glass Regular`, top quick-action bar, `6-8 dp` `[ESTIMATE]` section bands, consistent icon parity per group, max 1 submenu level, upward priority reversal near bottom edge, `HapticFeedback.heavyImpact()`.
- **Behaviour to keep**: Selection mode multi-select, `OverlayEntry(` in `selection_bottom_bar.dart`, swipe actions mirrored in `•••` menus, `SpotiFLACArtistSurface` contrast checks.
- **Phone checks**: Long-press rows/cards for context menu morph and haptic; tap `•••` near screen bottom to verify upward ordering.

### Phase 1E: Shared Collection Chrome, Artwork, Badges & Refresh/Animation Helpers (8 files)
- **Goal**: Standardize `CollectionScaffold`, artwork caching/decoding sizes, lossless/explicit badges, error/empty states, and shared animation utilities.
- **Files to edit (8)**:
  1. `lib/widgets/collection_scaffold.dart`
  2. `lib/widgets/cached_cover_image.dart`
  3. `lib/widgets/player_artwork.dart`
  4. `lib/widgets/audio_quality_badges.dart`
  5. `lib/widgets/error_card.dart`
  6. `lib/widgets/app_refresh_indicator.dart`
  7. `lib/widgets/animation_utils.dart`
  8. `lib/widgets/pinned_section_sliver_list.dart`
- **Exact DNA values**:
  - Artwork corners: `6-8 dp` (40-48 dp thumbs), `10-12 dp` (cards), `12-16 dp` (hero) `[ESTIMATE]`, always `ClipRSuperellipse` before shadows, bounded `cacheWidth`/`cacheHeight`.
  - Quality badges: `11 pt` Semibold `[ESTIMATE]` (`#8E8E93` `systemGray` for Lossless/Hi-Res, `secondarySystemFill` for Explicit `E` badge).
  - Empty / error cards: `48 dp` `tertiaryLabel` icon, `20 pt` Bold title, `15 pt` `secondaryLabel` body `[ESTIMATE]`, single `systemBlue` CTA.
- **Behaviour to keep**: `CollectionScaffold` nav-bar insets and selection coordination, `ErrorCard` retry callbacks, `audio_quality_badge_policy.dart` logic untouched.
- **Phone checks**: Verify smooth image scrolling with zero OOM/decode jank and crisp badges in Light & Dark modes.

---

## Phase 2: Tab Bar and Mini Player

### Phase 2A: Shell Navigation, Floating Capsule Tab Bar & Detached Search (6 files)
- **Goal**: Restyle the bottom navigation into a floating Liquid Glass capsule bar with a detached trailing circular Search button, scroll-down minimization, and bottom scroll-edge frost while keeping all SpotiFLAC tabs.
- **Files to edit (6)**:
  1. `lib/screens/main_shell.dart`
  2. `lib/screens/main_shell_startup_prompts.dart`
  3. `lib/widgets/spotiflac_bottom_bar.dart`
  4. `lib/widgets/expressive_navigation_bar.dart`
  5. `lib/widgets/nav_destination_icons.dart`
  6. `lib/widgets/lazy_tab_view.dart`
- **Exact DNA values**:
  - **Tab capsule**: Floating Liquid Glass Regular pill above `MediaQuery.paddingOf(context).bottom`; active tab icon filled + `11 pt` single-word label `[ESTIMATE]` in `systemBlue` (`#0088FF` / `#0091FF`); inactive icons `secondaryLabel`; `48-56 dp` detached circular Search button `[ESTIMATE]` trailing beside pill.
  - **Scroll-down minimization**: `.snappy` spring (`0.50 s, bounce 0.15`) collapses capsule into leading circular active-tab icon while Mini Player slides inline beside it; scrolling up or tapping/dragging active-tab icon (`selectionClick()`) expands both stacked pills.
  - **Scroll clearance**: `112 dp + MediaQuery.paddingOf(context).bottom` `[ESTIMATE]`.
- **Behaviour to keep**: `shellTabAt` / `shellIndexOfTab` destination mapping (Home, Library, optional Repo, Search, Settings), per-tab `Navigator` state & back-stack pop-to-root, startup prompts (update, announcement, SAF recovery, USB warning), `BackdropGroup` wrapper, tablet navigation rail, `shell_tab_style_switch_test.dart`.
- **Phone checks**: Scroll down/up on each tab to test tab bar collapse/inline recovery, drag/tap active tab icon, switch Material/SpotiFLAC, rotate to landscape/split-screen.

### Phase 2B: Floating Mini Player & Playback Feedback (6 files)
- **Goal**: Restyle `MiniPlayer` into the floating Liquid Glass Regular capsule (expanded stacked & collapsed inline states) with swipe-to-skip, tap/swipe-up zoom morph, and long-press menu.
- **Files to edit (6)**:
  1. `lib/widgets/mini_player.dart`
  2. `lib/widgets/overflow_marquee.dart`
  3. `lib/widgets/now_playing_indicator.dart`
  4. `lib/widgets/playback_feedback.dart`
  5. `lib/widgets/download_queue_feedback.dart`
  6. `lib/widgets/view_queue_snackbar_action.dart`
- **Exact DNA values**:
  - **Expanded Mini Player**: `52-56 dp` height, `12-16 dp` side margins, `8 dp` above tab bar `[ESTIMATE]`; leading `36-40 dp` cover (`8 dp` superellipse `[ESTIMATE]`), `15-16 pt` Semibold title `[ESTIMATE]`, trailing Play/Pause + Skip Forward (`44 dp` hit targets).
  - **Collapsed Inline**: Drops Skip Forward to protect title width while retaining cover, title, and Play/Pause.
  - **Gestures & Haptics**: Swipe L/R skips (`lightImpact()`), tap/swipe up opens Now Playing (`selectionClick()`), long press opens context menu (`heavyImpact()`).
  - **Playing wave & toasts**: Animated `audio-lines` indicator (freezes on pause / Reduce Motion); non-blocking top floating glass toast (`3 s` `[ESTIMATE]`).
- **Behaviour to keep**: `kNowPlayingArtworkHeroTag` geometry handoff, `mini_player_gestures_test.dart`, `overflow_marquee_test.dart`, `playback_feedback_test.dart`, `download_queue_feedback_test.dart`.
- **Phone checks**: Play a track, verify Mini Player swipe L/R skip, swipe up into Now Playing, scroll down for inline transition, long-press for context menu.

---

## Phase 3: Now Playing, Lyrics, Queue

### Phase 3A: Now Playing Screen, Route Morph & Ambient Backdrops (7 files)
- **Goal**: Restyle the full-screen Now Playing modal sheet with interactive drag-to-dismiss, cover-derived drifting mesh gradient / animated art backdrop, and playing/paused artwork scale spring.
- **Files to edit (7)**:
  1. `lib/screens/now_playing_screen.dart`
  2. `lib/routes/now_playing_route.dart`
  3. `lib/widgets/spotiflac_player_layout.dart`
  4. `lib/widgets/spotiflac_player_background.dart`
  5. `lib/widgets/spotiflac_player_artwork.dart`
  6. `lib/widgets/material_player_layout.dart`
  7. `lib/widgets/material_player_backdrop.dart`
- **Exact DNA values**:
  - **Sheet & Grabber**: Top corner radius `32-40 dp` `[ESTIMATE]`; grabber `36 x 5 dp` (`rgba(255,255,255,0.35)` `[ESTIMATE]`); Player Zoom Morph `0.45 s, bounce 0.00` `[ESTIMATE]`, interactive drag `.interactiveSpring` (`0.15 s, 0.14`), dismiss `.smooth` (`0.50 s, 0.00`).
  - **Artwork Stage**: `82-86%` screen width `[ESTIMATE]`, `12-16 dp` superellipse `[ESTIMATE]`; scales down to `0.80-0.85x` `[ESTIMATE]` when paused via `.bouncy`/`.snappy` spring.
  - **Backdrop**: Dark scrim over bright covers (`35%` alpha `[ESTIMATE]`); vibrant `BlendMode.plus` (`0.35-0.55` alpha `[ESTIMATE]`) on secondary foregrounds.
- **Behaviour to keep**: `NowPlayingRoute` drag-to-dismiss & `PopScope` back gesture collapse, `showAppBottomSheet` & no `PopupMenuButton` (`test/design_system_test.dart`), `embedded` desktop pane support, `now_playing_route_test.dart`, `app_orientation_test.dart`.
- **Phone checks**: Expand/collapse from Mini Player mid-gesture, pause/resume for artwork scale spring, test light-colored album covers for readable white/vibrant text.

### Phase 3B: Transport, Active-Drag Scrubber, Volume & Audio Output (8 files)
- **Goal**: Implement thick-on-drag Liquid Glass scrubber/volume bars, tabular timestamps, transport press bounce, and Android output route integration.
- **Files to edit (8)**:
  1. `lib/widgets/spotiflac_playback_button.dart`
  2. `lib/widgets/spotiflac_playback_time.dart`
  3. `lib/widgets/spotiflac_player_slider.dart`
  4. `lib/widgets/playback_seek_slider.dart`
  5. `lib/widgets/expressive_playback_transport.dart`
  6. `lib/widgets/expressive_seek_track.dart`
  7. `lib/widgets/player_volume_control.dart`
  8. `lib/widgets/audio_output_button.dart`
- **Exact DNA values**:
  - **Scrubber & Volume bars**: `6-7 dp` rest height `[ESTIMATE]` (no permanent thumb), expanding to `11-13 dp` `[ESTIMATE]` with Liquid Glass Clear lens during drag (`selectionClick()` / `lightImpact()`).
  - **Timestamps**: `11-12 pt` Semibold `[ESTIMATE]` with `FontFeature.tabularFigures()`, elapsed & `-remaining`.
  - **Transport**: Center Play/Pause `>= 56 dp` hit zone `[ESTIMATE]`, `0.88-0.92x` press scale `[ESTIMATE]`, `lightImpact()`; Prev restarts track (`> 3 s` `[ESTIMATE]`) / double-tap goes previous; long-press rewind/FF.
- **Behaviour to keep**: Hardware volume key sync, `AudioOutputButton` native channel (`com.spotiflac.app/audio_output`), `expressive_playback_transport_test.dart`, `expressive_seek_track_test.dart`, `player_volume_control_test.dart`, `audio_output_button_test.dart`.
- **Phone checks**: Scrub position and volume bars; verify no digit jitter on timestamps and verify native output switcher dialog opens.

### Phase 3C: Track Header, Quality Pill, Details, Actions & Landscape Player (8 files)
- **Goal**: Style Now Playing track header (`systemYellow` Favorite star, swipe-to-skip title, `•••` actions), tappable audio quality pill, player sheets, and landscape layout.
- **Files to edit (8)**:
  1. `lib/widgets/spotiflac_player_actions_sheet.dart`
  2. `lib/widgets/spotiflac_player_details_sheet.dart`
  3. `lib/widgets/player_details_sheet.dart`
  4. `lib/widgets/spotiflac_player_favorite_button.dart`
  5. `lib/widgets/spotiflac_artwork_contrast.dart`
  6. `lib/widgets/spotiflac_landscape_player.dart`
  7. `lib/widgets/player_gesture_regions.dart`
  8. `lib/widgets/player_metadata_title.dart`
- **Exact DNA values**:
  - **Track header**: `20 pt` Bold title `[ESTIMATE]` (marquee on overflow, swipe L/R skips), `17-18 pt` vibrant artist link `[ESTIMATE]` (opens Go to Artist/Album/Playlist menu), circular `32-36 dp` visual / `44 dp` hit Favorite star (`#FFD600` active) + `•••`.
  - **Quality pill**: `11 pt` Semibold `[ESTIMATE]` (`audio-waveform` + Lossless / Hi-Res / codec), tapping opens details sheet.
- **Behaviour to keep**: Favorite toggle persistence via `libraryCollectionsProvider`, landscape dual-pane support, `player_details_sheet_test.dart`, `spotiflac_landscape_player_test.dart`, `player_widget_ownership_test.dart`.
- **Phone checks**: Favorite/unfavorite, swipe title L/R, tap quality pill for codec/bit-depth/sample-rate sheet, rotate phone to landscape.

### Phase 3D: Time-Synced Lyrics & Lyrics Share (8 files)
- **Goal**: Restyle compact pinned header, beat-synced word sweep with soft inactive blur, duet/background alignment, and 150-char Lyrics Share card.
- **Files to edit (8)**:
  1. `lib/widgets/player_lyrics.dart`
  2. `lib/widgets/player_lyrics_section.dart`
  3. `lib/widgets/player_lyrics_controls.dart`
  4. `lib/widgets/player_lyrics_line_style.dart`
  5. `lib/widgets/player_lyrics_word_sweep.dart`
  6. `lib/widgets/lyric_gap_indicator.dart`
  7. `lib/widgets/lyric_scroll_motion.dart`
  8. `lib/screens/lyrics_share_screen.dart`
- **Exact DNA values**:
  - **Compact header**: `48-52 dp` cover `[ESTIMATE]` + 2-line title/artist + Favorite + `•••`.
  - **Lyrics typography**: `26-30 pt` Bold (`height 1.25-1.30`, `24-28 dp` gap `[ESTIMATE]`); active word sweeps `white 40-45%` -> `#FFFFFF` with `~1.4 dp` lift `[ESTIMATE]`; inactive lines blur (`sigma 1.5-4.0` `[ESTIMATE]`, cleared immediately while scrolling); background vocals `~18 pt` `[ESTIMATE]`; unsynced `20 pt` Semibold `[ESTIMATE]`.
  - **Interactions**: Tap line to seek (`selectionClick()`); long-press to share (`heavyImpact()`, up to `5` lines / `150` chars); auto-hide floating controls when idle.
- **Behaviour to keep**: `LyricsShareCard` (`360 x 640` logical / `1080 x 1920` export), word-by-word sync, tap-to-seek, `player_lyrics_*_test.dart`, `lyrics_share_screen_test.dart`.
- **Phone checks**: Play synced lyrics track, scroll manually (verify blur clears), tap line to seek, long-press to open and export Lyrics Share card.

### Phase 3E: Lyrics Sub-Lines & Queue / Up Next View (7 files)
- **Goal**: Restyle translation/pronunciation transitions, screen-awake helper, and Queue / Playing History sheet with Shuffle/Repeat/AutoPlay inverted mode pills.
- **Files to edit (7)**:
  1. `lib/widgets/aligned_lyric_pronunciation.dart`
  2. `lib/widgets/lyric_supplement_transition.dart`
  3. `lib/widgets/lyrics_screen_awake.dart`
  4. `lib/widgets/spotiflac_player_queue.dart`
  5. `lib/widgets/player_queue_sheet.dart`
  6. `lib/widgets/player_queue_dismissible.dart`
  7. `lib/widgets/player_track_swipe.dart`
- **Exact DNA values**:
  - **Mode pills**: Equal-width capsules for Shuffle, Repeat (`repeat` -> `repeat-1`), AutoPlay; active state inverts to bright white fill + dark glyph.
  - **Queue rows**: `44 dp` thumb `[ESTIMATE]`, title/artist, trailing drag handle (`selectionClick()` per slot, `CONFIRM` on drop); swipe left removes; pull down reveals Playing History.
- **Behaviour to keep**: `AutoMix` availability guard (hidden/disabled on Hi-Res Lossless), live queue reorder, `PlatformBridge.setScreenAwake`, `player_queue_dismissible_test.dart`, `player_track_swipe_test.dart`, `spotiflac_player_queue_test.dart`.
- **Phone checks**: Reorder queue items, swipe to remove, toggle Shuffle/Repeat/AutoPlay pills, check Playing History pull-down.

---

## Phase 4: Library, Album, Playlist, Artist

### Phase 4A: Library / Queue Tab Root & Selection (8 files)
- **Goal**: Restyle `QueueTab` root layout with monochrome category list rows, 2-column Recently Added grid, and multi-selection overlays.
- **Files to edit (8)**:
  1. `lib/screens/queue_tab.dart`
  2. `lib/screens/queue_tab_sections.dart`
  3. `lib/screens/queue_tab_helpers.dart`
  4. `lib/screens/queue_tab_navigation.dart`
  5. `lib/screens/queue_tab_selection.dart`
  6. `lib/screens/queue_tab_batch_actions.dart`
  7. `lib/screens/queue_tab_collection_items.dart`
  8. `lib/screens/queue_tab_widgets.dart`
- **Exact DNA values**:
  - **Header**: `34 pt` Bold Large Title collapsing to `17 pt` Semibold over scroll-edge frost; trailing circular glass `•••` / filter action (`44 dp` target).
  - **Category rows**: `~48-52 dp` height `[ESTIMATE]`, `22 dp` monochrome `label` icon `[ESTIMATE]`, `20 pt` Regular `[ESTIMATE]`, trailing `tertiaryLabel` chevron, `0.5 dp` inset hairline.
  - **Recently Added grid**: `22 pt` Bold section header `[ESTIMATE]`, `2` columns (`1` column at large accessibility scale), `16 dp` outer margin, `12-16 dp` gutter, `10 dp` superellipse `[ESTIMATE]`, `15 pt` title + `13 pt` `secondaryLabel` artist `[ESTIMATE]`.
- **Behaviour to keep**: Active queue + download history + local library paging (`_libraryPageSize = 300`), two-finger pinch grid resize, multi-select batch actions, `album_completeness_query_test.dart`, `local_library_lazy_loading_test.dart`.
- **Phone checks**: Scroll Library, switch All/Albums/Artists/Playlists/History/Queue, pinch-resize grid, test multi-select bar.

### Phase 4B: Queue Items, Filters & SpotiFLAC Library Screen (8 files)
- **Goal**: Restyle download queue progress items, filter sheets, and `SpotiFLACLibraryScreen` sub-views with fast scroller and animated grid.
- **Files to edit (8)**:
  1. `lib/screens/queue_tab_item_widgets.dart`
  2. `lib/screens/queue_tab_download_dialogs.dart`
  3. `lib/screens/queue_tab_download_labels.dart`
  4. `lib/screens/queue_tab_filter_sheet.dart`
  5. `lib/screens/queue_tab_filter_widgets.dart`
  6. `lib/screens/spotiflac_library_screen.dart`
  7. `lib/widgets/animated_library_sliver_grid.dart`
  8. `lib/widgets/library_fast_scroller.dart`
- **Exact DNA values**:
  - Queue rows: `56-60 dp` height `[ESTIMATE]`, `44-48 dp` thumb (`6-8 dp` superellipse `[ESTIMATE]`), monochrome progress bar (`systemBlue` active, `systemRed` failure).
  - Sheets & sort filters: `AppBottomSheet` (`24-32 dp` top radius `[ESTIMATE]`) + `SettingsGroup` rows.
- **Behaviour to keep**: Native download worker pause/resume/cancel/retry dialogs, completeness & format filters, `spotiflac_library_browse_test.dart`, `download_folder_recovery_dialog_test.dart`.
- **Phone checks**: Open sort/filter sheet, test active download progress row & retry dialog, browse SpotiFLAC Library Albums/Artists.

### Phase 4C: Track Folders, Favorites, Weekly Releases & Library Widgets (8 files)
- **Goal**: Restyle Loved, Wishlist, User Playlist folders, Favorite Artists, Weekly Releases, and shared library search/selection widgets.
- **Files to edit (8)**:
  1. `lib/screens/library_tracks_folder_screen.dart`
  2. `lib/screens/favorite_artists_screen.dart`
  3. `lib/screens/weekly_releases_screen.dart`
  4. `lib/widgets/library_search_results.dart`
  5. `lib/widgets/library_track_selection_bar.dart`
  6. `lib/widgets/library_selection_playback_actions.dart`
  7. `lib/widgets/local_library_artwork_builder.dart`
  8. `lib/widgets/library_playlist_drag_source.dart`
- **Exact DNA values**:
  - Playlist/folder rows: `56-60 dp` `[ESTIMATE]`, `44-48 dp` thumb (`6-8 dp` superellipse `[ESTIMATE]`), `68 dp` inset hairline `[ESTIMATE]`.
  - Play / Shuffle equal-width monochrome pill buttons (`48-50 dp` tall, `12 dp` gap `[ESTIMATE]`).
- **Behaviour to keep**: `CollectionScaffold`, `SelectionModeMixin`, M3U8 import/export, drag-to-reorder, `library_toolbar_test.dart`, `liked_local_tracks_test.dart`, `playlist_playback_test.dart`, `listening_and_releases_screen_test.dart`.
- **Phone checks**: Open Loved/Playlist folder, drag-reorder playlist tracks, check Favorite Artists & Weekly Releases pull-to-refresh.

### Phase 4D: Album, Downloaded Album, Local Album & Playlist Screens (8 files)
- **Goal**: Restyle detail headers with immersive artwork-tinted canvas, centered `220-250 dp` cover, equal-width monochrome Play/Shuffle pair, and clean tracklist rows.
- **Files to edit (8)**:
  1. `lib/screens/album_screen.dart`
  2. `lib/screens/downloaded_album_screen.dart`
  3. `lib/screens/local_album_screen.dart`
  4. `lib/screens/playlist_screen.dart`
  5. `lib/screens/extension_collection_screens.dart`
  6. `lib/screens/collapsing_header_scroll_mixin.dart`
  7. `lib/screens/selection_mode_mixin.dart`
  8. `lib/widgets/album_description.dart`
- **Exact DNA values**:
  - Floating top chrome: circular Clear glass Back (`chevron-left`) + trailing Add/Download & `•••`; scroll fades title into centered `17 pt` Semibold over scroll-edge frost.
  - Centered square cover `220-250 dp` (`12 dp` superellipse `[ESTIMATE]`), `22 pt` Bold album title `[ESTIMATE]`, `17 pt` artist link `[ESTIMATE]`, `13 pt` genre/year/quality badge (`11 pt` `#8E8E93`).
  - Equal-width Play & Shuffle (`48-50 dp` tall, `12 dp` gap `[ESTIMATE]`, `secondarySystemBackground` fill + `label` text).
  - Track rows: `48-52 dp` (album) / `56-60 dp` (playlist) `[ESTIMATE]`, `0.5 dp` inset hairline.
- **Behaviour to keep**: `CollectionScaffold(` & `SelectionModeMixin` (`test/design_system_test.dart`), `AlbumCache` TTL, CUE virtual track snackbar, `album_track_metadata_test.dart`, `downloaded_album_now_playing_test.dart`, `local_album_playback_controls_test.dart`, `collection_track_rebuild_test.dart`.
- **Phone checks**: Open online Album, Downloaded Album, Local Album, and Playlist; test scroll header collapse, Play/Shuffle, multi-select, and back navigation.

### Phase 4E: Artist, Concerts & Collection Support Widgets (8 files)
- **Goal**: Restyle Artist page to iOS 27 centered editorial hero, 4-track Top Songs preview, horizontal carousels, Concerts cards, and motion header banners.
- **Files to edit (8)**:
  1. `lib/screens/artist_screen.dart`
  2. `lib/screens/artist_screen_discography.dart`
  3. `lib/screens/artist_screen_widgets.dart`
  4. `lib/screens/artist_concerts_screen.dart`
  5. `lib/screens/concert_detail_screen.dart`
  6. `lib/widgets/artist_concerts_button.dart`
  7. `lib/widgets/motion_header_banner.dart`
  8. `lib/widgets/disc_separator_chip.dart`
- **Exact DNA values**:
  - **Artist hero**: Edge-to-edge `340-400 dp` portrait/motion art `[ESTIMATE]` + bottom scrim; top glass Back, Favorite star (`systemYellow`), and `•••`. Centered `34 pt` Bold artist name `[ESTIMATE]` + Play Artist button + Favorite star.
  - **Sections**: `22 pt` Bold headers `[ESTIMATE]`, Top Songs (initial preview + See All), `28-32 dp` vertical section gap `[ESTIMATE]`, `12 dp` carousel gutter `[ESTIMATE]`.
- **Behaviour to keep**: `_ArtistCache`, discography fetch dialog, `ConcertCalendarService.add` channel, `artist_album_selection_test.dart`, `artist_concerts_test.dart`, `concert_detail_screen_test.dart`.
- **Phone checks**: Open an Artist page with banner art, toggle Favorite star, browse Albums/Singles/Concerts, tap Concert detail & Add to Calendar.

---

## Phase 5: Home and Search

### Phase 5A: Home Tab Root, Intro & Explore Shelves (6 files)
- **Goal**: Restyle Home tab with `34 pt` Large Title + trailing `32-36 dp` profile avatar, horizontal snap shelves (Explore/Top Picks, Recently Played, Recently Added, On Repeat), and clean typography without boxed borders.
- **Files to edit (6)**:
  1. `lib/screens/home_tab.dart`
  2. `lib/screens/home_tab_intro.dart`
  3. `lib/screens/home_tab_explore.dart`
  4. `lib/screens/home_tab_recent.dart`
  5. `lib/screens/home_tab_helpers.dart`
  6. `lib/widgets/explore_featured_section.dart`
- **Exact DNA values**:
  - **Header**: `34 pt` Bold left-aligned title + `32-36 dp` circular profile avatar `[ESTIMATE]` collapsing to centered `17 pt` Semibold.
  - **Hero shelf**: `22 pt` Bold section title `[ESTIMATE]`, `260 x 320 dp` editorial cards (`12 dp` superellipse `[ESTIMATE]`) with bottom scrim; `16 dp` margin, `12 dp` gap `[ESTIMATE]`.
  - **Mid shelves**: `156 dp` square art `[ESTIMATE]`, `15 pt` title + `13 pt` `secondaryLabel` artist `[ESTIMATE]`, `28-32 dp` section gap `[ESTIMATE]`.
- **Behaviour to keep**: `HomeTabMode` (`combined`, `browse`, `search`), `AppCrashBanner`, extension initialization listeners, `home_search_tabs_test.dart`, `explore_featured_section_test.dart`.
- **Phone checks**: Scroll Home shelves vertically and horizontally, verify avatar tap opens Profile, test pull-to-refresh and empty/offline extension states.

### Phase 5B: Search Surface, Scope Bar, URL/CSV Import & Card Actions (8 files)
- **Goal**: Restyle Search tab/results (bottom-anchored glass search capsule, 2-segment Catalog/Library scope bar, recent searches, 2-column Browse categories/cards) and track action badges.
- **Files to edit (8)**:
  1. `lib/screens/home_tab_search_results.dart`
  2. `lib/screens/home_tab_widgets.dart`
  3. `lib/screens/home_tab_import.dart`
  4. `lib/widgets/downloadable_cover.dart`
  5. `lib/widgets/in_library_badge.dart`
  6. `lib/widgets/preview_button.dart`
  7. `lib/widgets/track_collection_quick_actions.dart`
  8. `lib/widgets/track_detail_actions.dart`
- **Exact DNA values**:
  - **Bottom search bar**: Liquid Glass Regular capsule above IME keyboard with leading `search` and trailing `x` clear (`44 dp` target).
  - **Scope bar**: 2-segment Liquid Glass capsule (`Catalog / Online` vs `Library`); recent searches list when query empty.
  - **Category tiles**: `2`-column landscape `16:10` cards (`12 dp` superellipse `[ESTIMATE]`) with `15-17 pt` Bold white label `[ESTIMATE]` over bottom scrim.
- **Behaviour to keep**: Live search debounce (`800 ms`), URL paste import, CSV import flow, `DownloadServicePicker` / `downloadSingleTrack`, `home_search_tabs_test.dart`, `preview_button_layout_test.dart`.
- **Phone checks**: Tap Search circle, type query, switch Catalog/Library scope, paste a music URL, test track preview & quick-download.

---

## Phase 6: Settings, Dialogs and the Rest

### Phase 6A: Track Metadata Screen & Split Parts (8 files)
- **Goal**: Restyle `TrackMetadataScreen` using monochrome/inset grouped metadata cards, cover header, and action sheets.
- **Files to edit (8)**:
  1. `lib/screens/track_metadata_screen.dart`
  2. `lib/screens/track_metadata_actions.dart`
  3. `lib/screens/track_metadata_cards.dart`
  4. `lib/screens/track_metadata_convert.dart`
  5. `lib/screens/track_metadata_lyrics.dart`
  6. `lib/screens/track_metadata_screen_cover.dart`
  7. `lib/screens/track_metadata_screen_display.dart`
  8. `lib/screens/track_metadata_screen_menu.dart`
- **Exact DNA values**: Grouped `secondarySystemGroupedBackground` cards (`12 dp` superellipse `[ESTIMATE]`), `0.5 dp` inset dividers, `17 pt` / `15 pt` / `13 pt` Inter hierarchy, `systemRed` delete actions.
- **Behaviour to keep**: Next/previous track swipe/navigation, FFmpeg conversion, ReplayGain scan, lyrics fetch/copy, `track_metadata_*_test.dart` (8 suites), `spotiflac_library_actions_test.dart`.
- **Phone checks**: Open metadata for a downloaded/local track, inspect tags/lyrics/file info, trigger convert & menu actions.

### Phase 6B: Track Metadata SpotiFLAC, Edit Sheet & Audio Analysis (8 files)
- **Goal**: Restyle SpotiFLAC metadata layout, `EditMetadataSheet`, metadata rows, and Hi-Res/spectrogram cards.
- **Files to edit (8)**:
  1. `lib/screens/track_metadata_spotiflac.dart`
  2. `lib/screens/track_metadata_edit_sheet.dart`
  3. `lib/screens/track_metadata_edit_autofill.dart`
  4. `lib/screens/track_metadata_edit_cover.dart`
  5. `lib/screens/track_history_snapshot.dart`
  6. `lib/widgets/spotiflac_metadata_row.dart`
  7. `lib/widgets/audio_analysis_widget.dart`
  8. `lib/widgets/hires_check_card.dart`
- **Exact DNA values**: Elevated sheet surfaces (`#FFFFFF` / `#1C1C1E`), `tertiarySystemFill` fields, `24-32 dp` sheet corners `[ESTIMATE]`, `11 pt` Semibold quality pills.
- **Behaviour to keep**: Metadata autofill, cover picker/resize, `MetadataPersistenceService` save, `audio_analysis_*_test.dart`, `hires_check_card_test.dart`, `track_history_snapshot_test.dart`.
- **Phone checks**: Open Edit Metadata sheet, test autofill preview & cover resize picker, run Hi-Res analysis card.

### Phase 6C: Setup, Tutorial, Equalizer, Network Storage & Listening Stats (8 files)
- **Goal**: Restyle onboarding (`SetupScreen`, `TutorialScreen`), `EqualizerScreen`, `NetworkStorageScreen`, and `ListeningStatisticsScreen`.
- **Files to edit (8)**:
  1. `lib/screens/setup_screen.dart`
  2. `lib/screens/setup_steps.dart`
  3. `lib/screens/tutorial_screen.dart`
  4. `lib/screens/equalizer_screen.dart`
  5. `lib/screens/equalizer_curve.dart`
  6. `lib/screens/equalizer_widgets.dart`
  7. `lib/screens/network_storage_screen.dart`
  8. `lib/screens/listening_statistics_screen.dart`
- **Exact DNA values**: `34 pt` Large Title headers, `48-52 dp` capsule CTAs, `systemBlue` primary action / `systemGreen` active switches, continuous superellipse cards (`10-12 dp` `[ESTIMATE]`).
- **Behaviour to keep**: SAF setup folder watcher, EQ curve & JSON import/export, SMB/WebDAV/Subsonic connection & download-folder selection, `setup_screen_recovery_test.dart`, `equalizer_test.dart`, `network_storage_screen_test.dart`, `listening_and_releases_screen_test.dart`.
- **Phone checks**: Open Equalizer (drag faders, open Presets sheet), Network Storage, and Listening Statistics.

### Phase 6D: Listening Rewind & Extension Repo Screens (6 files)
- **Goal**: Restyle Listening Rewind story slides and Extension Repository discovery/details screens.
- **Files to edit (6)**:
  1. `lib/screens/listening_rewind_screen.dart`
  2. `lib/screens/listening_rewind_slides.dart`
  3. `lib/screens/listening_rewind_story.dart`
  4. `lib/screens/listening_rewind_widgets.dart`
  5. `lib/screens/repo_tab.dart`
  6. `lib/screens/repo/extension_details_screen.dart`
- **Exact DNA values**: `34 pt` Large Title on Repo tab, `AppSearchField` glass pill, `systemBlue` primary install CTA, `12 dp` superellipse repo cards `[ESTIMATE]`.
- **Behaviour to keep**: `showListeningRewind` period sheet & story share export, repo registry URL dialog, category filter chips, `listening_rewind_test.dart`, `loading_layout_regression_test.dart`.
- **Phone checks**: Open Repo tab, filter categories, open an Extension detail page, launch Listening Rewind story.

### Phase 6E: Settings Root, Appearance, App, Profile, About, Donate & Shortcuts (8 files)
- **Goal**: Restyle Settings root and top-level preference pages with iOS inset grouped lists (`systemGroupedBackground`, monochrome/subtle category icons, clean `SettingsTab` search).
- **Files to edit (8)**:
  1. `lib/screens/settings/settings_tab.dart`
  2. `lib/screens/settings/appearance_settings_page.dart`
  3. `lib/screens/settings/appearance_settings_page_widgets.dart`
  4. `lib/screens/settings/app_settings_page.dart`
  5. `lib/screens/settings/profile_settings_page.dart`
  6. `lib/screens/settings/about_page.dart`
  7. `lib/screens/settings/donate_page.dart`
  8. `lib/screens/settings/keyboard_shortcuts_page.dart`
- **Exact DNA values**: `#F2F2F7` / `#000000` grouped canvas, `#FFFFFF` / `#1C1C1E` card groups (`12-24 dp` superellipse `[ESTIMATE]`), `0.5 dp` inset dividers, `systemBlue` active accent & links, `32-36 dp` avatar `[ESTIMATE]`.
- **Behaviour to keep**: Settings search catalog navigation, profile avatar/name persistence, donation goal remote config, `appearance_settings_test.dart`, `settings_search_test.dart`, `user_profile_test.dart`, `orphan_cleanup_dialog_test.dart`.
- **Phone checks**: Search inside Settings, toggle Appearance options (glass clarity, style, theme mode), open Profile/About/Donate.

### Phase 6F: Settings Downloads, Extensions & Priority Pages (8 files)
- **Goal**: Restyle Download settings, Fallback Priority, Extensions management, Extension detail settings, and Provider Priority pages.
- **Files to edit (8)**:
  1. `lib/screens/settings/download_settings_page.dart`
  2. `lib/screens/settings/download_settings_page_widgets.dart`
  3. `lib/screens/settings/download_fallback_extensions_page.dart`
  4. `lib/screens/settings/extensions_page.dart`
  5. `lib/screens/settings/extensions_page_widgets.dart`
  6. `lib/screens/settings/extension_detail_page.dart`
  7. `lib/screens/settings/extension_detail_page_widgets.dart`
  8. `lib/screens/settings/provider_priority_page.dart`
- **Exact DNA values**: Inset grouped cards, `systemGreen` switches, `systemRed` remove extension actions, `44 dp` touch targets.
- **Behaviour to keep**: Extension `.zip` install, OAuth login launch, health diagnostics, priority links, `adaptive_overlay_test.dart`, `extension_priority_links_test.dart`, `extension_settings_ui_test.dart`.
- **Phone checks**: Open Download Settings, Extensions, and an Extension Detail page; verify OAuth/health/priority rows.

### Phase 6G: Settings Files, Library, Playback, Lyrics & Metadata (8 files)
- **Goal**: Restyle Storage/Files, Library scan settings, Playback/Audio output settings, Lyrics settings, and Metadata settings.
- **Files to edit (8)**:
  1. `lib/screens/settings/files_settings_page.dart`
  2. `lib/screens/settings/files_settings_page_widgets.dart`
  3. `lib/screens/settings/library_settings_page.dart`
  4. `lib/screens/settings/library_settings_page_widgets.dart`
  5. `lib/screens/settings/playback_settings_page.dart`
  6. `lib/screens/settings/lyrics_settings_page.dart`
  7. `lib/screens/settings/lyrics_provider_priority_page.dart`
  8. `lib/screens/settings/metadata_settings_page.dart`
- **Exact DNA values**: Grouped inset rows, `systemGreen` switches, `AppProgressIndicator` scan progress bar, `secondarySystemBackground` segmented choices.
- **Behaviour to keep**: SAF directory picker, folder/filename template editor, library scan/pause/cancel, USB bit-perfect/AAudio warnings, `autoplay_settings_test.dart`, `playback_automation_settings_test.dart`, `folder_template_settings_test.dart`, `library_settings_cleanup_test.dart`.
- **Phone checks**: Open Files, Library, Playback, and Lyrics settings; check dialog confirmations and segmented controls.

### Phase 6H: Settings Separators, Priority Lists, Backup, Cache & Logs (7 files)
- **Goal**: Restyle remaining settings sub-pages (`MetadataSeparatorSettingsPage`, priority lists, backup/restore, cache management, and diagnostic logs).
- **Files to edit (7)**:
  1. `lib/screens/settings/metadata_separator_settings_page.dart`
  2. `lib/screens/settings/metadata_provider_priority_page.dart`
  3. `lib/screens/settings/provider_priority_list_page.dart`
  4. `lib/screens/settings/backup_restore_page.dart`
  5. `lib/screens/settings/cache_management_page.dart`
  6. `lib/screens/settings/log_screen.dart`
  7. `lib/screens/settings/log_screen_widgets.dart`
- **Exact DNA values**: Inset grouped cards, monospace/tabular log metadata (`12-13 pt` `[ESTIMATE]`), `systemRed` destructive cache/clear actions.
- **Behaviour to keep**: Backup ZIP export/import, cache size calculation & clearing, log search/filter/export, `backup_restore_picker_test.dart`, `metadata_separator_settings_test.dart`, `log_selection_test.dart`.
- **Phone checks**: Open Cache Management, Backup & Restore, and Logs; verify log search/filter & cache clear dialogs.

### Phase 6I: Standalone Dialogs & Action Sheets (8 files)
- **Goal**: Restyle update/announcement dialogs, service picker, playlist picker, batch convert, duplicate review, and re-enrich modals to elevated iOS sheets/dialogs.
- **Files to edit (8)**:
  1. `lib/widgets/update_dialog.dart`
  2. `lib/widgets/app_announcement_dialog.dart`
  3. `lib/widgets/download_service_picker.dart`
  4. `lib/widgets/playlist_picker_sheet.dart`
  5. `lib/widgets/batch_convert_sheet.dart`
  6. `lib/widgets/duplicate_review_sheet.dart`
  7. `lib/widgets/re_enrich_review_sheet.dart`
  8. `lib/widgets/re_enrich_field_dialog.dart`
- **Exact DNA values**: Elevated surface (`#FFFFFF` / `#1C1C1E`), `24-32 dp` sheet top radius `[ESTIMATE]`, `0.5 dp` hairline dividers, `systemBlue` confirm CTA, `systemRed` destructive delete in duplicate review.
- **Behaviour to keep**: All modal return values & service/provider callbacks, `update_checker_test.dart`, `download_service_picker_drag_test.dart`, `duplicate_review_sheet_test.dart`, `re_enrich_feedback_test.dart`, `spotiflac_collection_sheets_test.dart`.
- **Phone checks**: Trigger `DownloadServicePicker`, `PlaylistPickerSheet`, `BatchConvertSheet`, and `DuplicateReviewSheet`.

### Phase 6J: Remaining Auxiliary Sheets, Settings Sub-Widgets & Crash Banner (8 files)
- **Goal**: Restyle remaining standalone sheets/pickers (`OpenOnPlatformSheet`, `CrossExtensionShareSheet`, `LyricsProviderPicker`, `AudioInfoSheet`, `AutoMixSettings`, `DiscardChangesDialog`, `IosLibraryFolderSheet`, `AppCrashBanner`).
- **Files to edit (8)**:
  1. `lib/widgets/open_on_platform_sheet.dart`
  2. `lib/widgets/cross_extension_share_sheet.dart`
  3. `lib/widgets/lyrics_provider_picker.dart`
  4. `lib/widgets/audio_info_sheet.dart`
  5. `lib/widgets/automix_settings.dart`
  6. `lib/widgets/discard_changes_dialog.dart`
  7. `lib/widgets/ios_library_folder_sheet.dart`
  8. `lib/widgets/app_crash_banner.dart`
- **Exact DNA values**: Elevated sheet surfaces, `12 dp` superellipse option rows `[ESTIMATE]`, `systemRed` discard/crash warning accents, `44 dp` targets.
- **Behaviour to keep**: `open_on_platform_sheet_test.dart`, `lyrics_provider_picker_test.dart`, `audio_info_sheet_test.dart`, `automix_settings_test.dart`, `app_crash_report_test.dart`.
- **Phone checks**: Open Audio Info sheet, Lyrics Provider Picker, and AutoMix settings sheet from Playback settings.

---

## Phase 7: Consistency, Accessibility, Performance

### Phase 7A: Hard-Coded Token Cleanup & Remaining Widgets (8 files)
- **Goal**: Eliminate stray hard-coded colors, `BorderRadius.circular`, `fontSize`, and `Duration` literals flagged in `redesign/THEME_AUDIT.md` in remaining auxiliary widgets so everything routes through `AppTokens`, `AppleMusicColors`, and `AppMotion`.
- **Files to edit (8)**:
  1. `lib/widgets/metadata_editor_fields.dart`
  2. `lib/widgets/metadata_candidate_tile.dart`
  3. `lib/widgets/metadata_text_field.dart`
  4. `lib/widgets/metadata_barcode.dart`
  5. `lib/widgets/extension_row.dart`
  6. `lib/widgets/extension_repo_card.dart`
  7. `lib/widgets/extension_health.dart`
  8. `lib/widgets/swipe_delete_dismissible.dart`
- **Exact DNA values**: Superellipse radii (`6-8` / `10-12` / `12-16 dp` `[ESTIMATE]`), semantic labels/fills, `.snappy` / `.interactiveSpring` swipe/expand curves.
- **Behaviour to keep**: Extension row layout & health indicators, swipe-delete confirmation callbacks, `extension_row_layout_test.dart`, `retail_barcode_test.dart`.
- **Phone checks**: Re-run static grep audit (`THEME_AUDIT.md`) and confirm remaining UI literals are only intentional scrims/swatches.

### Phase 7B: Accessibility Audit (Dynamic Type 200%, TalkBack, High Contrast, Reduce Motion) (8 files)
- **Goal**: Verify and refine 200%+ `TextScaler` reflow (2-col -> 1-col grid collapse), TalkBack `Semantics` labels/toggles on glass icon buttons, Light-mode `systemYellow` / `systemBlue` High Contrast safeguards, and Reduce Motion/Transparency fallbacks.
- **Files to edit (8)**:
  1. `lib/widgets/app_icon_button.dart`
  2. `lib/widgets/spotiflac_chrome.dart`
  3. `lib/widgets/spotiflac_bottom_bar.dart`
  4. `lib/widgets/mini_player.dart`
  5. `lib/screens/now_playing_screen.dart`
  6. `lib/screens/queue_tab.dart`
  7. `lib/screens/home_tab.dart`
  8. `test/accessibility_guidelines_test.dart`
- **Exact DNA values**: `>= 44 x 44 pt` (`48 x 48 dp` `[ESTIMATE]`) hit targets; High Contrast `systemBlue` `#1E6EF4` (Light `4.57:1`) / `#5CB8FF` (Dark); Light Favorite star contrast badge/stroke or `#B26A00` `[ESTIMATE]`; Reduce Motion `180-200 ms` `[ESTIMATE]` opacity fade; 200%+ text scale grid collapse.
- **Behaviour to keep**: All `test/accessibility_guidelines_test.dart`, `test/design_system_test.dart`, and `test/source_contracts_test.dart` assertions intact.
- **Phone checks**: Test Android Accessibility settings on phone: Font size 200%, High Contrast Text, Remove Animations (`ANIMATOR_DURATION_SCALE = 0`), Battery Saver, and TalkBack focus traversal across every main tab and Now Playing.

### Phase 7C: Impeller GPU Blur, Jank & Thermal Budgeting Verification (6 files)
- **Goal**: Profile release/profile APK on the connected Android phone (`flutter run --profile`) to eliminate `saveLayer()` jank, verify `BackdropGroup` pass collapsing, confirm bounded `cacheWidth`/`cacheHeight` artwork decodes, and calibrate blur sigmas.
- **Files to edit (6)**:
  1. `lib/widgets/spotiflac_chrome.dart`
  2. `lib/widgets/spotiflac_liquid_backdrop.dart`
  3. `lib/widgets/spotiflac_player_background.dart`
  4. `lib/widgets/material_player_backdrop.dart`
  5. `lib/widgets/cached_cover_image.dart`
  6. `lib/widgets/player_artwork.dart`
- **Exact DNA values**: Frame budget `< 16 ms` at 60 fps (`< 8.3 ms` at 120 fps `[ESTIMATE]`); shared `BackdropFilter.grouped` identical parameters (no non-null bounded blurs inside groups); `Clip.antiAlias` instead of `Clip.antiAliasWithSaveLayer`; `RepaintBoundary` around scrolling lists & animated Now Playing backdrop; `cacheWidth`/`cacheHeight` = `displayDp * devicePixelRatio`.
- **Behaviour to keep**: `spotiflac_glass_*_test.dart` and `cached_cover_decode_test.dart` contracts, shader fallback on non-Impeller devices.
- **Phone checks**: Profile scrolling Home, Library grid, and Now Playing / Lyrics in Flutter DevTools on phone; confirm zero shader compilation stutter and smooth 60/120 fps raster times.

---

## Conflicts & Missing Values

### Conflicts
1. **Color & Default Style vs Forbidden Paths (`.agents/rules/ui-redesign.md`)**: `APPLE_MUSIC_DNA.md` §1 & §4 uses the iOS 27.2 monochrome + `systemBlue` (`#0088FF`/`#0091FF`) + `systemYellow` (`#FFCC00`/`#FFD600`) + `systemRed` (`#FF383C`/`#FF4245`) system, whereas `lib/models/theme_settings.dart` and `lib/providers/theme_provider.dart` (both **forbidden** paths) hardcode `SpotiFLACAccent.red` as default and `defaultAppThemeStyle()` as `AppThemeStyle.material` on Android. Also `SpotiFLACAccent` has no monochrome/iOS 27.2 enum value unless `lib/models/` and `lib/providers/` are opened with your permission.
2. **Icon Packages (`pubspec.yaml`)**: `APPLE_MUSIC_DNA.md` §9.1 prescribes `phosphoricons_flutter` and `lucide_icons_flutter`, while `pubspec.yaml` currently only has `cupertino_icons` and `material_symbols_icons`. Adding UI icon packages in `pubspec.yaml` is permitted by `.agents/rules/ui-redesign.md`, but you must confirm whether to add `phosphoricons_flutter` / `lucide_icons_flutter` or stick with `material_symbols_icons` + `cupertino_icons`.
3. **Android Thermal Tier Channel vs Forbidden Paths**: `APPLE_MUSIC_DNA.md` §11.1 recommends Android `PowerManager.addThermalStatusListener()` over a `MethodChannel`, while `android/`, `lib/services/`, and platform channels are **forbidden** under `.agents/rules/ui-redesign.md`. Without permission to touch `android/`/`lib/services/`, Phase 7C must rely on existing `spotiflacGlassLevelProvider` / `deviceSupportsBackdropBlurProvider` / `spotiflacGlassClarity`.
4. **Navigation Destinations vs "Keep All Features"**: `APPLE_MUSIC_DNA.md` §8 models Apple Music's 4 tabs (`Home`, `New`, `Radio`, `Library`) + Search circle, whereas SpotiFLAC's `MainShell` has `Home`, `Library`, conditional `Repo`, `Search` (SpotiFLAC mode), and `Settings` (page on SpotiFLAC phone, tab in Material). Restyling must preserve all SpotiFLAC destinations without dropping `Repo` or `Settings` access.
5. **Android Back Transition (`app_theme.dart` vs `APPLE_MUSIC_DNA.md` §11.2)**: `APPLE_MUSIC_DNA.md` §11.2 recommends `PredictiveBackPageTransitionsBuilder`, whereas `lib/theme/app_theme.dart` intentionally sets `FadeForwardsPageTransitionsBuilder` to work around `flutter#152323` (predictive back popping behind root modals). Keeping `FadeForwardsPageTransitionsBuilder` avoids breaking modal back navigation unless tested safe on Flutter `3.47.7`.
6. **Music Pins Shelf**: `APPLE_MUSIC_DNA.md` §9.2.2 includes a top 6-item `Pinned` grid on Library with tap actions (Open/Play/Shuffle), which requires new model/provider persistence (`lib/models/`, `lib/providers/`, `lib/services/`), conflicting with *"Keep all current features and add none"* and forbidden paths.
7. **Pinning Tests (`test/design_system_test.dart`, `test/spotiflac_*_test.dart`)**: `test/design_system_test.dart` strictly pins `expandedTitleScale` (only `app_sliver_header.dart`), `AppSheetHandle` (only `app_bottom_sheet.dart`), `OverlayEntry(` (only `selection_bottom_bar.dart` and `app_menu_button.dart`), `CollectionScaffold(`, and icon-button tooltips; `test/spotiflac_*_test.dart` pin existing `SpotiFLACTheme` colors/tokens/fonts. Any visual redesign must either satisfy those assertions or update widget-test assertions without deleting checks.

### Missing Values
1. **No `redesign/before/` screenshots or phone metadata**: Device `9ASACS000006TL` is currently `offline` in `adb devices`, so zero `[MEASURED: file]` values, phone model/Android version, or live baseline screenshots exist yet.
2. **Unpublished Apple HIG pixel constants (`[ESTIMATE]` in `APPLE_MUSIC_DNA.md`)**:
   - Blur sigmas (`24-28` Regular, `12-16` Clear, `10-18` Standard), saturation (`1.6-1.8x`), tint alphas (`0.62-0.72` light, `0.58-0.68` dark), specular rim width (`1.0-1.25 dp`), outer hairline (`0.08-0.18`), ambient shadow (`(0, 8)`, blur `24`, alpha `0.12-0.22`), brightness flip threshold (`~0.68`).
   - Floating chrome sizes: Mini Player height (`52-56 dp`), margins (`12-16 dp`), tab-bar gap (`8 dp`), Search circle (`48-56 dp`), scroll-edge frost band (`30-48 dp`), bottom scroll clearance (`112 dp + bottom inset`).
   - Card/screen dimensions: Home hero (`260 x 320 dp`), Recently Played (`156 dp`), Artist hero (`340-400 dp`), Album cover (`220-250 dp`), Now Playing cover (`82-86%` width, `0.80-0.85x` paused scale), scrubber rest/drag heights (`6-7 dp` -> `11-13 dp`), sheet radius (`32-40 dp`), grabber (`36 x 5 dp`), context menu width (`250-270 dp`), press scale (`0.96`, transport `0.90`).
   - `Inter` v4 `FontVariation.opticalSize` formula on Android (`fontSize * 0.75` vs `fontSize`, clamped `14..32`) and per-style `letterSpacing` tweaks.
   - Synced lyrics blur sigmas (`1.5-4.0`), word sweep lift (`~1.4 dp`), background vocal size (`~18 pt`), and Reduce Motion fade duration (`180-200 ms`).
   - High Contrast secondary/destructive/favorite hex values marked `[ESTIMATE]` in `APPLE_MUSIC_DNA.md` §4.1.
