# 009. Settings: tasks

**Plan:** [plan.md](plan.md)

Each task is a small step that leaves the build green. `[P]` marks tasks that can be done in parallel with the one before. Tick a task when it lands on `main`.

## Story 1: the monthly digest (P1)

- [x] T001 Write the story 1, FR-001 to FR-003 and D47 tests (they fail)
- [x] T002 `build: add app_settings and package_info_plus` with decisions A23 and A24, the two services and their fakes
- [x] T003 `settings: the digest switch and time on a Settings sheet` until the story 1 tests pass, with `sheetPage` moved to `ui/core`

## Story 2: backup and export (P2)

- [x] T004 Export row (disabled until spec 013) and the backup line, with its test

## Story 3: about (P3)

- [x] T005 Version, the privacy line and the licences row, with its test

## Polish

- [x] T006 Update the design system, the decision log (D47's Settings), the device checks and the roadmap
- [ ] T007 Run the settings checks on an iPhone and an Android phone, including the system settings page
