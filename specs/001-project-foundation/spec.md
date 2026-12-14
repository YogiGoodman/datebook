# 001. Project foundation

**Status:** Done · **Milestone:** M1 · **Depends on:** nothing

The empty app every later spec builds on: the Flutter project, the folder structure, strict analysis, localisation, the design tokens, routing, the architecture test and continuous integration. When this is done, anyone can clone the repository, follow [setup](../../docs/setup.md), and run a themed, localised app that shows one placeholder screen.

## User stories

### Story 1: Clone and run (P1)

A contributor clones the repository, follows the setup guide, and runs the app on an iPhone simulator and an Android emulator.

**Why P1:** nothing else can be built or reviewed without it.

**Independent test:** on a clean machine with the pinned Flutter version, the commands in setup succeed in order.

**Acceptance scenarios**

1. **Given** a fresh clone and the pinned Flutter version, **when** the contributor runs `flutter pub get`, the `build_runner` command and `flutter run`, **then** the app launches showing the placeholder Coming up screen with the title from the ARB file.
2. **Given** the app is running, **when** the system switches between light and dark, **then** the screen follows it using the theme tokens.
3. **Given** the app is running with text size at 200%, **when** the placeholder screen is shown, **then** nothing overflows.

### Story 2: Every push is checked (P1)

The owner pushes a branch and continuous integration reports whether formatting, analysis and tests pass.

**Why P1:** C12 depends on it from the first commit.

**Independent test:** push a branch with a formatting error, then fix it.

**Acceptance scenarios**

1. **Given** a pull request, **when** it is opened or updated, or a commit lands on `main`, **then** CI regenerates code, checks formatting, runs `flutter analyze` and runs `flutter test` with the Flutter version from `pubspec.yaml`.
2. **Given** a commit with an unformatted file or an analyser info, **when** CI runs, **then** the run fails and names the file.
3. **Given** the test job, **when** it runs, **then** it runs the suite with the process time zone set to `UTC`, `Pacific/Kiritimati` and `America/Los_Angeles`.

### Story 3: Layer rules are enforced (P2)

A contributor who imports a plugin into `lib/domain/` sees the build fail with a message that names the rule.

**Why P2:** keeps C5 and C4 true without relying on review.

**Independent test:** add a forbidden import in a scratch commit and run `flutter test test/architecture_test.dart`.

**Acceptance scenarios**

1. **Given** a file in `lib/domain/` (outside `use_cases/`) that imports `package:flutter/`, a plugin, `lib/data/` or `lib/ui/`, **when** the architecture test runs, **then** it fails naming the file and the import.
2. **Given** a file in `lib/ui/` that imports `lib/data/services/` or `package:drift`, **when** the test runs, **then** it fails.
3. **Given** `DateTime.now(` anywhere in `lib/` except `lib/utils/clock.dart`, **when** the test runs, **then** it fails.

## Requirements

- **FR-001**: The project MUST be created with package name `datebook`, organisation `com.yogigoodman`, platforms `ios` and `android` only (A1, A16).
- **FR-002**: `pubspec.yaml` MUST pin the exact Flutter version under `environment.flutter` (A11).
- **FR-003**: The folder structure MUST match [folder structure](../../docs/architecture/folder-structure.md), with only the folders this spec uses created.
- **FR-004**: `analysis_options.yaml` MUST include `flutter_lints`, enable `strict-casts`, `strict-inference` and `strict-raw-types`, and enable the extra rules listed in the plan. The project MUST analyse with no issues.
- **FR-005**: Localisation MUST use ARB files and gen-l10n (A14), with `app_en.arb` holding the app title and placeholder screen strings, and `en` as the only supported locale.
- **FR-006**: `lib/ui/core/themes/` MUST define the colour, type, spacing, size, radius, shadow and motion tokens in the [design system](../../docs/design/design-system.md), and a light and a dark `ThemeData` built from them.
- **FR-007**: `lib/utils/` MUST provide `Result<T>` (`Ok`, `Err`) and `Clock` (`SystemClock`), each with tests.
- **FR-008**: Routing MUST use go_router with one route, `/coming-up`, as the initial location (A6).
- **FR-009**: `lib/config/dependencies.dart` MUST exist as the single place where repository and service providers are declared, empty except for `clockProvider`.
- **FR-010**: `test/architecture_test.dart` MUST enforce the import rules in the [architecture overview](../../docs/architecture/overview.md#layers) and the `DateTime.now` ban.
- **FR-011**: `.github/workflows/ci.yml` MUST run on every pull request and every push to `main`: codegen, `dart format --set-exit-if-changed`, `flutter analyze`, and `flutter test` under three process time zones.
- **FR-012**: Generated files MUST be git-ignored (A10).
- **FR-013**: The display name MUST be "Datebook" on both platforms. iPhone MUST be portrait only; iPad MUST allow every orientation.
- **FR-014**: Android MUST target Flutter's default SDK levels for the pinned version, keep `allowBackup` on, and ship `data_extraction_rules.xml` and `backup_rules.xml` that include the app's files and databases ([D69](../../docs/reference/ux-decision-log.md#decision-log)).
- **FR-015**: The app MUST use Flutter's default minimum OS versions for the pinned release; the plan records them.

## Success criteria

- **SC-001**: From a fresh clone, the setup commands reach a running app in under 15 minutes on a machine that already has Flutter, Xcode and Android Studio.
- **SC-002**: CI finishes in under 10 minutes.
- **SC-003**: `flutter analyze` reports no issues and every test passes.

## Out of scope

- Any feature screen, the database, notifications (specs 003, 004, 005 on).
- App icons and the launch screen (spec 015).
- Release signing (spec 015).
