# 006. Card detail: tasks

**Plan:** [plan.md](plan.md)

Each task is a small step that leaves the build green. `[P]` marks tasks that can be done in parallel with the one before. Tick a task when it lands on `main`. The spec is built in two pull requests, marked **PR A** and **PR B**.

## PR A: open and close (story 1)

- [x] T001 `card-detail: add the view model` (`CardDetailState`, other dates, notes) with story 1.3 tests
- [x] T002 `routing: add /card/:occasionId` with FR-001 tests
- [x] T003 `card-detail: lay out the detail` (Close bar, header, dates and notes in one scroll view) with FR-003 and accessibility tests
- [x] T004 `card-detail: grow the card from the stack` (hero, `AppMotion.expand`, Reduce Motion fade, stack's Open action) with story 1.1 and 1.4 tests
- [x] T005 `card-detail: swipe down to close` (`DetailDismiss`, back, cold-start Close) with story 1.2 tests

## PR B: options on hold (story 2)

- [x] T006 `ui: add the card actions` (`CardActionsMenu`, `CardActionsRow`, disabled actions) with story 2.1 tests and goldens
- [x] T007 `coming-up: hold a card for its options` with story 2.1 screen tests
- [x] T008 `card-detail: delete a date` (confirmation, delete, leave the detail, stack follows) with story 2.2 and 2.3 tests

## Polish

- [x] T009 Update the design system's component table and the roadmap; 006 is marked done when T010 passes
- [x] T011 `card-detail: move Edit to the top right` with FR-006 tests (D94)
- [x] T012 `ui: use the platform's close and save symbols` with FR-006 tests here and spec 007 FR-012 tests (D96)
- [x] T013 `ui: bar buttons on containers and roomier rows` with FR-006 tests here and spec 007 FR-013 tests (D97)
- [x] T014 Built with spec 007's T022 `ui: fixes from the Android check` (FR-007, D99)
- [ ] T010 Run the screen checklist on an iPhone and an Android phone, including the iOS hold-menu preview and the swipe-down feel
