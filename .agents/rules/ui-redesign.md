# UI Redesign Guardrails

Rules for all UI redesign work on branch `ui-redesign`.

## Editable Paths

You may edit only:
- `lib/theme/`
- `lib/widgets/`
- `lib/screens/`
- `lib/routes/`
- Font assets under `assets/fonts/`
- `pubspec.yaml` (font declarations and UI packages only)
- New user-facing strings in `lib/l10n/arb/app_en.arb` (and run `flutter gen-l10n` / `flutter pub get` without committing generated `lib/l10n/app_localizations*.dart`)
- Related UI and widget tests in `test/`

## Forbidden Paths & Contracts

You must **not** edit:
- `rust_backend/`
- `android/` (except the Phase 1 `.redesign` application ID suffix already applied in `android/app/build.gradle.kts`)
- `ios/`
- `lib/services/`
- `lib/providers/`
- `lib/models/`
- Platform channel names or method/event arguments (`com.spotiflac.app/*`)
- Stored setting keys or database schemas (`app_settings`, SQLite tables, SharedPreferences keys)

**Stop-and-ask rule**: If a desired UI change appears to require touching any forbidden path, channel contract, or stored key, **stop and ask the user** before making that change.

## Mandatory Conventions (from `CONTRIBUTING.md` & `test/`)

1. **Icon button tooltips**: Every `IconButton` and `AppIconButton` must pass a non-empty `tooltip` (enforced by `test/design_system_test.dart`).
2. **Localization**: Keep all user-facing strings localized in `lib/l10n/arb/app_en.arb` with `@key` metadata and read them via `context.l10n`.
3. **No em dash character**: Never write the em dash character (`U+2014`) in code, comments, strings, docs, or commit messages. Use a comma, colon, parentheses, or a new sentence.
4. **Never delete test checks**: Preserve all existing assertions in `test/design_system_test.dart`, `test/source_contracts_test.dart`, and widget tests. If a refactor moves a pinned symbol or file path, update the path/assertion only after confirming it does not weaken the check.
5. **Design-system invariants**:
   - Keep `CollectionScaffold` and `SelectionModeMixin` on collection screens.
   - Keep `AppSheetHandle` in `lib/widgets/app_bottom_sheet.dart` and modal sheet shapes in theme files.
   - Keep `OverlayEntry` confined to `selection_bottom_bar.dart` and `app_menu_button.dart`.
   - Keep `expandedTitleScale` confined to `app_sliver_header.dart`.
   - Support both `AppThemeStyle.material` (including dynamic color & AMOLED) and `AppThemeStyle.spotiflac` (`context.isSpotiFLAC`).
