# Theme & Visual System Audit

## 1. Dual Theme Architecture

Visual style is stored in `ThemeSettings` (`lib/models/theme_settings.dart`, key `theme_style`) via `themeProvider` (`lib/providers/theme_provider.dart`) and built by `DynamicColorWrapper` (`lib/theme/dynamic_color_wrapper.dart`):

- **`AppThemeStyle.material`** (`lib/theme/app_theme.dart`): Material 3 (`useMaterial3: true`), wallpaper dynamic color via `DynamicColorBuilder` or seed color (`kDefaultSeedColor` via `ColorScheme.fromSeed`), optional AMOLED pure black surfaces (`Colors.black` background with neutral container ladder `0xFF111111` -> `0xFF161616` -> `0xFF1F1F1F` -> `0xFF2A2A2A`), and `MaterialExpressiveScope` (`lib/theme/material_expressive.dart`) bridging `material_ui` and `material_3_expressive`.
- **`AppThemeStyle.spotiflac`** (`lib/theme/spotiflac_theme.dart`): iPhone visual counterpart independent of wallpaper colors. Uses `SpotiFLACAccent` (red default: light `rgb(204, 46, 51)`, dark `rgb(255, 69, 58)`), iOS grouped surfaces (`#FFFFFF`/`#F2F2F7` light, `#000000`/`#1C1C1E`/`#2C2C2E`/`#3A3A3C` dark), secondary text (`#6C6C70` light, `#98989F` dark), `NoSplash.splashFactory`, and glass controls (`glassClarity` default `kDefaultSpotiFLACGlassClarity` 0.75, `glassOutlines`, `SpotiFLACGlassLevel`). `SpotiFLACSettingsTheme` wraps settings pages with iOS inset grouped surfaces (`radiusCard: 24`, `#F2F2F7` / `#000000` background).

### Page Transitions
Both `AppTheme` and `SpotiFLACTheme` configure:
- Android: `FadeForwardsPageTransitionsBuilder` (intentional workaround for `flutter#152323` predictive-back nested Navigator bug).
- iOS / macOS: `CupertinoPageTransitionsBuilder`.

## 2. Design Tokens (`AppTokens` in `lib/theme/app_tokens.dart`)

Accessed via `context.tokens` (falls back to `AppTokens.standard`).

| Token | `AppTokens.standard` (Material Mobile) | `AppTokens.desktop` (Material Desktop) | `SpotiFLACTheme.tokens` (SpotiFLAC) |
| --- | --- | --- | --- |
| `radiusBadge` / `Thumb` / `Cover` | `6` / `8` / `12` | `6` / `8` / `12` | `5` / `6` / `10` |
| `radiusControl` / `Card` / `Sheet` | `16` / `20` / `28` | `16` / `20` / `28` | `12` / `12` / `32` |
| `gapXs` / `Sm` / `Md` / `Lg` / `Xl` | `4` / `8` / `12` / `16` / `24` | `4` / `8` / `12` / `16` / `24` | `4` / `8` / `12` / `16` / `24` |
| `coverMini` / `Compact` / `List` | `44` / `48` / `56` | `44` / `40` / `44` | `38` / `48` / `56` |
| `headerExpandedHeight` | `120` | `96` | `120` |
| `headerExpandedTitleSize` / `Collapsed` / `Subtitle` | `28` / `20` / `16` | `28` / `20` / `16` | `34` / `17` / `20` |
| `motionFast` / `Medium` / `Slow` | `150ms` / `250ms` / `400ms` | `150ms` / `250ms` / `400ms` | `180ms` / `220ms` / `380ms` |
| `rowPaddingH` / `V` / `VCompact` | `20` / `16` / `12` | `16` / `10` / `6` | `16` / `10` / `8` |
| `rowIconGap` / `DividerIndent` / `ChevronSize` | `16` / `56` / `24` | `12` / `52` / `20` | `12` / `52` / `18` |
| `trackRowPaddingV` / `rowMinHeight` | `10` / `0` | `6` / `0` | `12` / `28` |
| `lyricsLineHeight` / `PaddingV` | `1.4` / `10` | `1.4` / `10` | `1.3` / `16` |
| `playerControlGap` / `dialogInsetH` | `20` / `40` | `20` / `40` | `12` / `24` |

## 3. Fonts, Icons, Motion, and Artwork Palettes

- **Fonts (`pubspec.yaml`)**:
  - `Google Sans Flex` (`assets/fonts/GoogleSansFlex.ttf`): default Material font; Display/Headline/Title roles apply `FontVariation('ROND', 100)`, while body/label keep `ROND 0`.
  - `Inter` (`assets/fonts/InterVariable.ttf`): default SpotiFLAC font on non-Apple platforms unless `useSystemFont` or a custom imported font (`customFontFamilyProvider`) is chosen.
- **Icons**:
  - Call sites pass `Icons.*` through `AppIcon` / `context.adaptiveIcon`.
  - Material mode maps `Icons.*` to **Material Symbols Rounded** (`lib/theme/material_symbols.dart`, `material_symbols_icons`).
  - SpotiFLAC mode maps `Icons.*` to **CupertinoIcons** (`lib/theme/spotiflac_icons.dart`, `spotiflacIconFor`, plus RTL-aware `spotiflacArrowForward`).
- **Motion (`lib/theme/app_motion.dart`)**:
  - `AppMotion` wraps `M3EMotion` springs (`expressiveSpatialFast`, `expressiveSpatialDefault`, `expressiveSpatialSlow`, `effectsFast`, `effectsDefault`) via `SpringCurve` when `materialExpressiveEnabled(context)` is true (Material style + animations enabled). SpotiFLAC and reduced-motion fall back to caller-supplied `AppMotionSpec`.
- **Artwork Palettes (`lib/theme/cover_palette.dart`, `lib/theme/player_artwork_theme.dart`)**:
  - `CoverPalette` quantizes artwork (`QuantizerCelebi` + `Score.score`, bounded 32-entry cache) and derives `ColorScheme` / `HeaderPalette`; `isNearGrayscaleCover` (HCT chroma <= 12) produces monochrome schemes when `neutralGrayscale: true`.
  - `PlayerArtworkTheme` scopes the active track's artwork `ColorScheme` locally around Material player surfaces and desktop headers, animating scheme transitions via `AppMotion.effects`.

## 4. Audit of Hard-Coded Values Outside `lib/theme/`

Automated scan across `596` `.dart` files outside `lib/theme/` and `lib/l10n/` (with UI focus on `lib/screens/`, `lib/widgets/`, `lib/controllers/`, `lib/routes/`, `lib/app.dart`, `lib/main.dart`):

| Category | Matches Found | Top Files & Observations |
| --- | --- | --- |
| **Hard-coded Colors** (`Color(0x`, `Color.from`, `Colors.*`) | `473` total (`471` in UI layers) | `lyrics_share_screen.dart` (26, custom share card palettes), `queue_tab_collection_items.dart` (21), `concert_detail_screen.dart` (20), `equalizer_widgets.dart` (20), `settings_tab.dart` (18, category icon badge `MaterialColor`s), `appearance_settings_page_widgets.dart` (17, accent swatch previews), `now_playing_screen.dart` (16), `spotiflac_artist_header.dart` (15), `animation_utils.dart` (13), `spotiflac_chrome.dart` (11), `spotiflac_landscape_player.dart` (11), `artist_screen_widgets.dart` (11), `track_metadata_cards.dart` (10), `extension_collection_screens.dart` (10). Many are intentional translucent black/white scrims (`Colors.black.withValues`, `Colors.white`) or category accent swatches, while others duplicate surface/badge colors. |
| **Hard-coded `fontSize` & `BorderRadius.circular`** | `507` in UI layers (`164` `fontSize:` across `lib/`, `BorderRadius.circular` across UI) | `fontSize:` top files: `concert_detail_screen.dart` (9), `audio_analysis_spectrogram.dart` (8), `log_screen_widgets.dart` (8), `library_settings_page_widgets.dart` (7), `album_detail_header.dart` (7), `artist_concerts_screen.dart` (7), `artist_screen_widgets.dart` (7). `BorderRadius.circular(` top files: `tutorial_screen.dart` (13), `update_dialog.dart` (11), `extension_detail_page_widgets.dart` (10), `appearance_settings_page_widgets.dart` (9), `extension_details_screen.dart` (8), `queue_tab_collection_items.dart` (8), `repo_tab.dart` (8), `home_tab_explore.dart` (8), `track_metadata_cards.dart` (8). These often bypass `context.tokens.radius*` and `textTheme`. |
| **Hard-coded `Duration(...)`** | `413` total (`232` in UI layers) | UI animation/debounce/transition durations outside `AppTokens.motion*` / `AppMotion`: `tutorial_screen.dart` (12), `player_lyrics.dart` (10), `animation_utils.dart` (9), `queue_tab_item_widgets.dart` (6), `main_shell.dart` (5), `spotiflac_playback_button.dart` (5), `spotiflac_landscape_player.dart` (5), `setup_screen.dart` (5), `now_playing_route.dart` (400ms/300ms route durations). |

**Design system contract tests (`test/design_system_test.dart`)**:
- Every `IconButton` / `AppIconButton` must have a `tooltip`.
- Only `app_sliver_header.dart` may use `expandedTitleScale`.
- Only `app_bottom_sheet.dart` draws a drag handle (`AppSheetHandle`) and only `app_theme.dart` / `spotiflac_theme.dart` set `BottomSheetThemeData` shape.
- Only `selection_bottom_bar.dart` and `app_menu_button.dart` may use `OverlayEntry(`.
- Collection screens (`album_screen.dart`, `playlist_screen.dart`, `local_album_screen.dart`, `downloaded_album_screen.dart`, `library_tracks_folder_screen.dart`) must use `CollectionScaffold(`.
- `now_playing_screen.dart` uses `showAppBottomSheet` and no `PopupMenuButton`.
