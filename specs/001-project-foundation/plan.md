# 001. Project foundation: plan

**Spec:** [spec.md](spec.md)

## Approach

Create the project with `flutter create`, then shape it to the [folder structure](../../docs/architecture/folder-structure.md) and remove everything the template adds that Datebook doesn't use (the counter app, the default widget test, the macOS, web, Linux and Windows folders). Add the tooling (lints, localisation, codegen, CI) before any feature code, so the first feature commit is already checked.

Versions observed with Flutter 3.50.3 (stable, December 2026): iOS deployment target 15.0; Android `minSdk` 24, `targetSdk` and `compileSdk` 36. On this version `flutter create` imports Material from the `material_ui` package (`package:material_ui/material_ui.dart`); keep the import the template generates.

## Commands

```sh
flutter create --org com.yogigoodman --project-name datebook --platforms ios,android \
  --description "Keeps the dates that matter, on your device." .
flutter pub add flutter_riverpod go_router intl \
  'flutter_localizations:{"sdk":"flutter"}'
flutter pub add dev:build_runner
```

`cupertino_icons`, which the template adds, is removed: Datebook uses Material icons only (C1). Current `build_runner` has removed `--delete-conflicting-outputs`, so no command passes it.

`freezed`, `drift` and the notification packages arrive with the specs that use them (002 to 004), so each dependency lands with its first user.

## Files

| File | What it holds |
|---|---|
| `pubspec.yaml` | `environment: sdk: ^3.14.3, flutter: 3.50.3`; `flutter: generate: true` |
| `analysis_options.yaml` | Below |
| `l10n.yaml` | Below |
| `.gitignore` | Template entries plus `*.g.dart`, `*.freezed.dart`, `lib/l10n/generated/`, `coverage/` |
| `lib/main.dart` | `runApp(ProviderScope(child: DatebookApp()))` |
| `lib/ui/core/datebook_app.dart` | `MaterialApp.router` with both themes, `AppLocalizations` delegates, `supportedLocales`, the router |
| `lib/config/dependencies.dart` | `final clockProvider = Provider<Clock>((ref) => const SystemClock());` |
| `lib/routing/routes.dart` | `abstract final class Routes { static const comingUp = '/coming-up'; }` |
| `lib/routing/router.dart` | `GoRouter router()` with the one route |
| `lib/utils/result.dart` | `sealed class Result<T>` with `Ok<T>(T value)` and `Err<T>(Object error, [StackTrace?])`, plus `Result.guard` for async calls |
| `lib/utils/clock.dart` | `abstract interface class Clock { DateTime now(); }`, `SystemClock` |
| `lib/l10n/app_en.arb` | `appTitle` ("Datebook"), `comingUpTitle` ("Coming up"), `comingUpPlaceholder` ("Your dates will appear here.") |
| `lib/ui/core/themes/app_colors.dart` | `AppColors` page and ink colours; `CardPalette` enum-keyed light and dark pairs |
| `lib/ui/core/themes/app_typography.dart` | `AppTypography` text styles, system font |
| `lib/ui/core/themes/app_spacing.dart` | `AppSpacing`, `AppSizes`, `AppRadii`, `AppShadows` |
| `lib/ui/core/themes/app_motion.dart` | `AppMotion` springs, curves and durations |
| `lib/ui/core/themes/app_theme.dart` | `ThemeData light()` and `dark()` from the tokens |
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | Placeholder `ComingUpScreen` showing the two strings |
| `test/utils/result_test.dart`, `test/utils/clock_test.dart` | Unit tests |
| `test/config/dependencies_test.dart`, `test/ui/core/themes/app_theme_test.dart` | Clock provider and theme tests |
| `test/ui/coming_up/widgets/coming_up_screen_test.dart` | Smoke test in light, dark and 200% text with the accessibility guidelines |
| `test/architecture_test.dart` | Import and pattern rules |
| `testing/fakes/fixed_clock.dart` | `FixedClock(DateTime)` |
| `.github/workflows/ci.yml` | Below |
| `ios/Runner/Info.plist` | `CFBundleDisplayName` Datebook; iPhone orientations portrait only; iPad all four |
| `android/app/src/main/AndroidManifest.xml` | `android:label="Datebook"`, `allowBackup="true"`, `fullBackupContent`, `dataExtractionRules` |
| `android/app/src/main/res/xml/data_extraction_rules.xml`, `backup_rules.xml` | Include `file`, `database` and `sharedpref` domains for cloud backup and device transfer |

### analysis_options.yaml

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - lib/l10n/generated/**

linter:
  rules:
    - always_declare_return_types
    - always_use_package_imports
    - avoid_dynamic_calls
    - avoid_void_async
    - cancel_subscriptions
    - close_sinks
    - directives_ordering
    - discarded_futures
    - prefer_final_locals
    - prefer_single_quotes
    - require_trailing_commas
    - unawaited_futures
    - unnecessary_ignore
    - use_named_constants
```

### l10n.yaml

```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-dir: lib/l10n/generated
output-localization-file: app_localizations.dart
nullable-getter: false
```

### .github/workflows/ci.yml

```yaml
name: CI
on:
  push:
    branches: [main]
  pull_request:
jobs:
  check:
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false
      matrix:
        tz: [UTC, Pacific/Kiritimati, America/Los_Angeles]
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version-file: pubspec.yaml
          cache: true
      - run: flutter pub get
      - run: dart run build_runner build
      - run: dart format --output=none --set-exit-if-changed lib test testing
        if: matrix.tz == 'UTC'
      - run: flutter analyze
        if: matrix.tz == 'UTC'
      - run: flutter test --coverage
        env:
          TZ: ${{ matrix.tz }}
```

Pin each action to a full commit SHA when the workflow is written, with the version in a trailing comment.

### Architecture test

`test/architecture_test.dart` lists every `.dart` file under `lib/` (skipping generated files), reads its `import` and `export` lines, and checks them against a table of rules: for each folder prefix, the import prefixes it may not use. Failures list every `file: import` pair, not just the first. Rules:

| Files under | Must not import |
|---|---|
| `lib/domain/` except `lib/domain/use_cases/` | `package:flutter/`, `package:drift`, any plugin package, `package:datebook/data/`, `package:datebook/ui/`, `package:datebook/config/`, `package:datebook/routing/` |
| `lib/domain/use_cases/` | `package:flutter/`, `package:drift`, plugins, `package:datebook/ui/`, `package:datebook/data/database/`, `package:datebook/data/services/**/*_local.dart` |
| `lib/data/` | `package:datebook/ui/`, `package:datebook/routing/` |
| `lib/ui/` | `package:drift`, plugins, `package:datebook/data/services/`, `package:datebook/data/database/` |
| `lib/utils/` | anything under `package:datebook/` except `lib/utils/`, and `package:flutter/` |

"Plugins" is the list of platform plugin packages in `pubspec.yaml`, kept in the test as a constant and extended as plugins are added. A second test fails on `DateTime.now(` outside `lib/utils/clock.dart`.

## Test plan

| Scenario | Test |
|---|---|
| Story 1, scenario 1 | `coming_up_screen_test.dart`: `'shows the localised title'` |
| Story 1, scenario 2 | `coming_up_screen_test.dart`: `'uses the dark theme when the platform is dark'` |
| Story 1, scenario 3 | `coming_up_screen_test.dart`: `'has no overflow at 200% text on a 320 × 568 window'` |
| Story 2 | CI run on the first pull request, plus a deliberate failing commit checked once and reverted |
| Story 3, scenarios 1 to 3 | `architecture_test.dart`, with a self-test that feeds the rule checker a forbidden import string |
| FR-007 | `result_test.dart`, `clock_test.dart` |

## Risks

- **Golden and font differences across machines.** No goldens in this spec; they start with the first component in spec 005.
- **`subosito/flutter-action` reading the version.** It reads `environment.flutter` from `pubspec.yaml`; if a future version stops, pin `flutter-version` in the workflow and note it in A11.
