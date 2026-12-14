# 001. Project foundation: tasks

**Plan:** [plan.md](plan.md)

Each task was one branch commit; the pull request is squash-merged. `[P]` marks a task that can be done in parallel with the one before.

## Setup

- [x] T001 `build: create the Flutter project` with the `flutter create` command in the plan; delete the counter app and default test; keep `ios/` and `android/` only
- [x] T002 `build: pin Flutter and ignore generated files` (pubspec `environment.flutter`, `.gitignore`)
- [x] T003 `build: turn on strict analysis` (`analysis_options.yaml`; fix anything it reports)
- [x] T004 `ci: check format, analysis and tests on every push` (`.github/workflows/ci.yml`)

## Story 1 (P1): clone and run

- [x] T005 `utils: add Result and Clock` with their tests and `testing/fakes/fixed_clock.dart`
- [x] T006 [P] `l10n: set up gen-l10n with the English ARB file`
- [x] T007 [P] `ui: add design tokens and the light and dark themes`
- [x] T008 `config: provide the clock through Riverpod` (`lib/config/dependencies.dart`)
- [x] T009 `ui: add the app shell and the placeholder Coming up screen` with go_router and its widget tests (light, dark, 200% text, accessibility guidelines)
- [x] T010 `ios: name the app Datebook and set orientations`
- [x] T011 [P] `android: name the app Datebook and include its data in backups`

## Story 3 (P2): layer rules

- [x] T012 `build: enforce layer imports and the DateTime.now ban` (`test/architecture_test.dart`)

## Polish

- [x] T013 `docs: correct setup commands from a fresh clone` (with `ci: drop a removed build_runner flag`)
- [x] T014 `specs: mark 001 done`
