# Baseline Checks (Phase 1)

Recorded on branch `ui-redesign` (branched from `main` at `db1e3ff`, `pubspec.yaml` version `5.2.7+166`) on Windows 11 x64.

## Toolchains Verified

- Git: `2.56.1.windows.2`
- Java: OpenJDK `25.0.5.1` (Eclipse Temurin `jdk-25.0.5.10002-hotspot`) matching `.github/workflows/ci.yml`
- Flutter: `3.47.7` (`.fvmrc`, patched via `dart scripts/prepare_flutter_sdk.dart`)
- Rust: `1.99.0-x86_64-pc-windows-msvc` (`rust_backend/rust-toolchain.toml`) with targets `aarch64-linux-android`, `armv7-linux-androideabi`
- Android SDK / NDK: `platforms/android-37.0`, `build-tools/37.0.0`, `cmake/4.1.2`, `ndk/30.0.16248370`, `ndk/28.2.13676358`
- Native Windows host tools: LLVM `23.1.7`, Visual Studio 2022 Build Tools (`MSVC 14.44.35207`)

## `flutter analyze`

Command: `flutter analyze`
Result: **Passed** (`No issues found! (ran in 89.2s)`)

## `flutter test`

Command: `flutter test`
Result: **Exited with code 1** (`+3342 ~43 -192`: `3,342` passed, `43` skipped, `192` failed)

### Breakdown of Existing Failures on Windows Host

All observed failures stem from running the Linux CI test suite (`ubuntu-latest` in `.github/workflows/ci.yml`) on a Windows host without `python3` / `ffmpeg` / Developer Mode symlinks:

1. **`python3` resolves to Windows Store stub (`9009`)**: `test/support/sqlite_process_database.dart` spawns `python3`, which hits `WindowsApps\python3.exe` instead of `Python312\python.exe`, failing SQLite-backed tests (`album_completeness_query_test.dart`, `album_completeness_test.dart`, `collection_removal_transaction_test.dart`, `download_queue_legacy_migration_test.dart`, `download_queue_read_test.dart`, `download_queue_persistence_test.dart`, etc.).
2. **Hard-coded POSIX path separators (`/`) or NTFS-invalid characters**: Tests expecting `/` paths (`extension_initialization_test.dart`, `ffmpeg_conversion_output_test.dart`, `ffmpeg_decryption_output_test.dart`, `ffmpeg_output_promotion_test.dart`, `playback_artwork_test.dart`, `player_artwork_theme_test.dart`, `music_player_media_metadata_test.dart`, `playback_session_restore_test.dart`) or `"` in filenames (`Song "live".m4a`).
3. **Windows symlink privilege (`errno = 1314`)**: `library_cleanup_test.dart` (`Cannot create link ... A required privilege is not held by the client`).
4. **Windows command-line length limit**: `physical_file_index_lookup_test.dart` (`ProcessException: The filename or extension is too long`).
5. **Other host-specific failures**: `native_library_contract_test.dart` (expected list mismatch).
6. **Skipped (`43`)**: FFmpeg/SMB/platform-gated tests skipped because `ffmpeg` / `TEST_SMB` are not configured on `PATH`.

## Baseline Android Build

Command:
`SPOTIFLAC_RUST_ANDROID_ABIS=arm64-v8a SPOTIFLAC_DISCORD_SDK=0 flutter build apk --debug --target-platform android-arm64`

Result: **Passed** (`Built build\app\outputs\flutter-apk\app-debug.apk`)
Application ID (`apkanalyzer.bat manifest application-id`): `com.spotiflac.app.redesign.debug`
