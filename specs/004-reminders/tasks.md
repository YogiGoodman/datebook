# 004. Reminders: tasks

**Plan:** [plan.md](plan.md)

## Setup

- [x] T001 `deps: add flutter_local_notifications and time zone packages` with Android desugaring
- [x] T002 `reminders: add reminder models and the copy port`

## Stories 1, 4, 5, 6 (planner)

- [x] T003 `reminders: plan monthly digests a week ahead` with story 1 tests
- [x] T004 `reminders: plan day-before nudges` with story 5 and 6 tests
- [x] T005 `reminders: cap the plan at 64` with the story 4 test
- [x] T006 `reminders: give each reminder a stable id and route` with FR-003 and story 7 tests

## Story 2 (words)

- [x] T007 `l10n: add digest and nudge messages`
- [x] T008 `l10n: write reminder text from the plan` (`ReminderCopyL10n`) with story 2 tests

## Story 3 (booking and staying in step)

- [x] T009 `data: add the time zone service`
- [x] T010 `data: book reminders with flutter_local_notifications` with conversion tests in eight zones
- [x] T011 `android: declare the boot receiver and no exact alarms`
- [x] T012 [P] `ios: route notification taps to Flutter`
- [x] T013 `reminders: rebook on start, resume and every change` (`RebookReminders`) with story 3 tests
- [x] T014 `reminders: add the on-device booking test` (`integration_test/reminders_test.dart`); asks for permission first, because iOS drops bookings without it; failed on the iOS 27 simulator before that, not yet passed on a device

## Polish

- [ ] T015 `specs: mark 004 done` after the device checklist passes on an iPhone and an Android phone
