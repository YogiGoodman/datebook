# 001. Project foundation: tasks

**Plan:** [plan.md](plan.md)

Each task is one commit. `[P]` marks a task that can be done in parallel with the one before.

## Setup

- [ ] T001 `build: create the Flutter project` with the `flutter create` command in the plan; delete the counter app and default test; keep `ios/` and `android/` only
- [ ] T002 `build: pin Flutter and ignore generated files` (pubspec `environment.flutter`, `.gitignore`)
- [ ] T003 `build: turn on strict analysis` (`analysis_options.yaml`; fix anything it reports)
- [ ] T004 `ci: check format, analysis and tests on every push` (`.github/workflows/ci.yml`)

## Story 1 (P1): clone and run

- [ ] T005 `utils: add Result and Clock` with their tests and `testing/fakes/fixed_clock.dart`
- [ ] T006 [P] `l10n: set up gen-l10n with the English ARB file`
- [ ] T007 [P] `ui: add design tokens and the light and dark themes`
- [ ] T008 `routing: add go_router with the Coming up route`
- [ ] T009 `ui: add the placeholder Coming up screen` with its widget tests (light, dark, 200% text, accessibility guidelines)
- [ ] T010 `ios: name the app Datebook and set orientations`
- [ ] T011 [P] `android: name the app Datebook and include its data in backups`

## Story 3 (P2): layer rules

- [ ] T012 `build: enforce layer imports and the DateTime.now ban` (`test/architecture_test.dart`)

## Polish

- [ ] T013 `docs: confirm setup steps from a fresh clone` (update `docs/setup.md` with anything learned)
- [ ] T014 `specs: mark 001 done`
