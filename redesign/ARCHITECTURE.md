# Architecture Overview

SpotiFLAC is a Flutter application backed by a Rust workspace (`rust_backend/`) and thin Android/iOS native platform bridges.

## Layer Stack (Top to Bottom)

| Layer | Location | Responsibility |
| --- | --- | --- |
| Entry & Routing | `lib/main.dart`, `lib/app.dart`, `lib/routes/now_playing_route.dart` | Startup bootstrap, `ProviderScope` hardware profile overrides, `GoRouter` (`/`, `/setup`, `/tutorial`), custom `NowPlayingRoute` slide/drag-to-dismiss transition |
| UI Screens | `lib/screens/` | Tab roots (`MainShell`, `HomeTab`, `QueueTab`, `RepoTab`, `SettingsTab`), detail pages, settings pages |
| Reusable Widgets | `lib/widgets/` | Design-system wrappers (`AppSliverHeader`, `AppBottomSheet`, `AppAlertDialog`, `SettingsGroup`, `CollectionScaffold`), `SpotiFLAC*` iOS-style chrome, desktop chrome (`lib/widgets/desktop/`) |
| Controllers | `lib/controllers/` | Shared UI logic, selection mixins (`SelectionModeMixin`), metadata editor (`MetadataEditorController`), batch track actions |
| State (Riverpod) | `lib/providers/` | Notifiers & derived providers (`settingsProvider`, `themeProvider`, `trackProvider`, `downloadQueueProvider`, `downloadHistoryProvider`, `localLibraryProvider`, `libraryCollectionsProvider`, `musicPlayerControllerProvider`, `extensionProvider`, `repoProvider`) |
| Services | `lib/services/` | `PlatformBridge`, SQLite stores (`app_state_database.dart`, `history_database.dart`, `library_database.dart`), `MusicPlayerService` / `MusicPlayerRuntime` / `MusicPlaybackDeck`, FFmpeg, network storage (SMB/WebDAV/Subsonic), notifications, widgets |
| Models | `lib/models/` | Immutable data models and `json_serializable` (`*.g.dart`) codecs (`AppSettings`, `Track`, `DownloadItem`, `UnifiedLibraryItem`, `ThemeSettings`, `Extension`) |
| Theme & L10n | `lib/theme/`, `lib/l10n/` | `DynamicColorWrapper`, `AppTheme`, `AppTokens`, `SpotiFLACTheme`, `AppMotion`, `CoverPalette`, ARB strings (`context.l10n`) |
| Native Bridges | `android/app/src/main/kotlin/com/spotiflac/app/`, `android/app/src/rust/`, `ios/Runner/` | Android `MainActivity` + services + UniFFI `RustCoreBackend`, iOS `AppDelegate` + `CoreBackend.swift` |
| Rust Backend | `rust_backend/crates/` | `core` (tags/lyrics/filenames/analysis), `network` (HTTP), `providers` (Deezer/MusicBrainz/lyrics), `extensions` (rquickjs runtime/downloads/library scan), `mobile` (UniFFI exports), `desktop` (C ABI FFI), `bindgen` |

### Transport Between Dart and Rust

`BackendChannel` (`lib/services/backend/backend_channel.dart`) switches by platform:
- **Android / iOS**: `MethodChannelBackend` (`lib/services/backend/method_channel_backend.dart`) over Flutter `MethodChannel` + `EventChannel`.
- **Windows / macOS / Linux**: `RustFfiBackend` (`lib/services/backend/rust_ffi_backend.dart`) calling `spotiflac_desktop` directly via `dart:ffi`.

## Platform Channels

| Channel | Type | Side | Purpose |
| --- | --- | --- | --- |
| `com.spotiflac.app/backend` | MethodChannel | Android (`MainActivity.kt`), iOS (`AppDelegate.swift`), Dart (`MethodChannelBackend`) | All core backend calls, Rust `ExtensionManager` dispatch, SAF helpers, library scan, native download worker |
| `com.spotiflac.app/download_progress_stream` | EventChannel | Android, iOS, Dart | Streaming download progress deltas (`seq`, `items`, `removed`, `reset`) |
| `com.spotiflac.app/library_scan_progress_stream` | EventChannel | Android, iOS, Dart | Polled local library scan progress (`total_files`, `scanned_files`, `current_file`, `progress_pct`, `is_complete`) |
| `com.spotiflac.app/usb_pcm` | MethodChannel | Android (`UsbBitPerfectPlugin.kt`), Dart (`MusicPlaybackDeck`) | USB bit-perfect / direct DAC & DSD playback control |
| `com.spotiflac.app/usb_pcm/events` | EventChannel | Android (`UsbBitPerfectPlugin.kt`), Dart | USB PCM playback state and device events |
| `com.spotiflac.app/audio_route` | MethodChannel | Android (`UsbBitPerfectPlugin.kt`), Dart (`audio_route_info.dart`) | Active audio output route and sample-rate / capability inspection |
| `com.spotiflac.app/audio_output` | MethodChannel | Android (`MainActivitySmallChannels.kt`), Dart (`AudioOutputButton`) | Native Android audio output switcher trigger |
| `com.spotiflac.app/audio_output/<id>` | MethodChannel | iOS (`AVRoutePickerView`), Dart (`AudioOutputButton`) | Per-platform-view iOS AirPlay/route picker appearance and `pickerChanged` events |
| `com.spotiflac.app/playback_notification` | MethodChannel | Android/iOS, Dart (`MusicPlayerRuntime`) | Playback notification state and media-action callbacks |
| `com.spotiflac.app/player_widget` | MethodChannel | Android (`PlayerWidgetProvider.kt`), iOS (`PlayerWidgetBridge.swift`), Dart (`PlayerWidgetService`) | Home-screen widget state, cover PNG sync, and launch commands |
| `com.spotiflac.app/haptics` | MethodChannel | Android (`MusicHapticsPlugin.kt`), iOS (`MusicHaptics.swift`), Dart (`music_haptics.dart`) | Beat-synced music haptic playback |
| `com.spotiflac.app/local_network` | MethodChannel | Android (`LocalNetworkPlugin.kt`), Dart (`LocalNetworkAccess`) | Android 17 LAN socket permission check and prompt |
| `com.spotiflac.app/concert_calendar` | MethodChannel | Android (`MainActivitySmallChannels.kt`), iOS (`ConcertCalendarBridge.swift`), Dart (`ConcertCalendarService`) | Native calendar event creation for artist concerts |
| `com.spotiflac.app/discord` | MethodChannel | Android/iOS (`third_party/spotiflac_discord`), Desktop (`DesktopDiscordChannel`) | Optional Discord Rich Presence (disabled when `SPOTIFLAC_DISCORD_SDK=0`) |
| `com.spotiflac.app/window` | MethodChannel | Desktop (`windows/runner/flutter_window.cpp`, macOS/Linux), Dart (`desktop_window.dart`) | Desktop window chrome, fullscreen state, mini-player window |

Large JSON responses (>= 256 KiB on mobile) are written to a temporary file and returned as `{"__json_file": "<path>"}`, read and deleted by `PlatformBridge`.

## Data Flows

### Download Flow (Android Native Worker & Fallback)

1. UI triggers `downloadSingleTrack` (`lib/widgets/track_detail_actions.dart`) or batch download in screens/sheets, calling `DownloadQueueNotifier.addToQueue` (`lib/providers/download_queue_provider.dart`).
2. `DownloadQueueNotifier` persists queue items (`download_queue_persistence.dart`) and runs `_processQueueSingleFlight`, checking connectivity policy and storage readiness.
3. On Android, `_tryProcessQueueWithAndroidNativeWorker` (`download_queue_provider_native_worker.dart`) checks `_canUseAndroidNativeWorker` (Android, `nativeDownloadWorkerEnabled`, `useExtensionProviders`, enabled download extension, valid SAF tree if SAF mode, no `network://` items).
4. `PlatformBridge.startNativeDownloadWorker` writes request & settings JSON files and invokes `com.spotiflac.app/backend` -> `MainActivity.handleStartNativeDownloadWorker` -> `DownloadService.startNativeQueueFromFiles` (foreground service). Remaining items use `appendNativeDownloadWorkerRequests` and `finishNativeDownloadWorkerPreparation`.
5. `DownloadService` processes items concurrently via `SafDownloadHandler.handle` -> `CoreBackend.downloadByStrategy` -> UniFFI `ExtensionManager.downloadByStrategy` (`rust_backend/crates/mobile/src/manager.rs` -> `extensions/src/backend/downloads.rs`).
6. `NativeDownloadFinalizer.finalize` moves/writes output (including SAF document publication & FFmpeg/ReplayGain if needed) and `NativeHistoryStore.upsert` writes SQLite history. `DownloadServiceSnapshot.kt` publishes item state.
7. Dart polls `PlatformBridge.getNativeDownloadWorkerSnapshot` (`NativeDownloadWorkerMonitor`), updates queue UI, acknowledges items, and reconciles SQLite history via `reconcileNativeDownloadHistory`.
8. **Fallback path** (iOS, desktop, or when native worker gate is false): `_downloadSingleItem` (`download_queue_provider_single_item.dart`) calls `PlatformBridge.downloadByStrategy`, finalizes in Dart (`download_file_finalizer.dart`), and writes history via `DownloadHistoryNotifier.addToHistory`.

### Playback Flow

1. Screen/widget calls `PlaybackController` (`lib/providers/playback_provider.dart`). If `playerMode` is external and the track is not `network://`, it launches via `open_filex`; otherwise it routes to `MusicPlayerController`.
2. `MusicPlayerController.playAll` (`lib/providers/music_player_provider.dart`) calls `ensureInitialized` -> `MusicPlayerRuntime.initialize` (`lib/services/music_player_runtime.dart`), creating `MusicPlayerHandler` (`lib/services/music_player_service.dart`) through `AudioService.init` (`third_party/audio_service`).
3. `MusicPlayerHandler.setQueueAndPlay` publishes `queue`, then `_playIndex` / `_loadIndex` resolves local paths, SAF content URIs (`content_uri_playback_cache.dart`), or `network://` proxies, publishes `mediaItem`, and calls `_startResolvedSource`.
4. `_startResolvedSource` loads the track into `MusicPlaybackDeck` (`lib/services/music_playback_deck.dart`), backed by `audioplayers` (`third_party/audioplayers_android` / `audioplayers_darwin`) on mobile/macOS or `media_kit` on Windows/Linux. If Android USB bit-perfect is enabled, it first attempts playback via `UsbBitPerfectPlugin.kt` (`com.spotiflac.app/usb_pcm`).
5. Player state and position stream through `_broadcastState` -> `MusicPlayerRuntime` streams -> `playbackStateProvider`, `currentMediaItemProvider`, `playbackPlayingProvider`, and `playQueueProvider`, driving `MiniPlayer`, `NowPlayingScreen`, `PlayerWidgetService`, `PlaybackNotificationProvider`, `ListeningRecorder`, and `DiscordPresenceService`.
