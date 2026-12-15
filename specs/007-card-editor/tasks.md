# 007. Card editor: tasks

**Plan:** [plan.md](plan.md)

Each task is a small step that leaves the build green. `[P]` marks tasks that can be done in parallel with the one before. Tick a task when it lands on `main`. The spec is built in four pull requests, marked **PR A** to **PR D**.

## PR A: add and edit a birthday (stories 1 and 3)

- [x] T001 `domain: add CardDraft and leastUsedColor` with FR-003 and draft tests
- [x] T002 `card-editor: add the view model` (new and edit drafts, save, delete, changes)
- [x] T003 `routing: add the editor sheet routes` with FR-001 tests
- [x] T004 `card-editor: lay out the sheet` (live card, name, date and year, Save dimmed, keyboard) with story 1 tests
- [x] T005 `card-editor: open it from Add and Edit` (+ in Coming up, Edit in the menu and detail, saved card to the front, save haptic, discard, Delete) with story 1.1 and story 3 tests

## PR B: kinds, people, colour and the nudge (stories 2, 5.2, 5.3)

- [x] T006 `card-editor: choose the occasion` (Anniversary's second person, In memory, Other's label) with story 2 tests
- [x] T007 `card-editor: choose colour, circle and the nudge` with story 5.2 and 5.3 tests

## PR C: notifications at the right moment (story 4)

- [x] T008 `card-editor: explain notifications after the first card` with story 4 tests

## PR D: photos (story 5.1)

- [x] T009 `photos: add the photo store` (A21, `image_picker`, resize, save) with fake-picker tests
- [x] T010 `card-editor: pick a photo from the sphere` with story 5.1 tests

## Polish

- [x] T011 Update the design system, the setup guide (photo permission strings) and the roadmap; 007 is marked done when T012 passes
- [x] T013 `card-editor: cap names and let a photo be removed` with story 1.5 and story 5.4 tests (D85, D86)
- [x] T014 `ui: apply one long-name rule to the card, editor and detail` with spec 005 story 6.5 and 6.6, FR-006 and detail tests (D87)
- [x] T015 `card-editor: use the platform's choices and confirmations` with FR-007 and FR-008 tests (D89, D90)
- [x] T016 `ui: even out the dark card tones` with D91 contrast tests and the dark goldens
- [x] T017 `ui: use Apple's tracking on iOS` with FR-010 tests (D93)
- [x] T018 `card-editor: use the platform's form colours and text levels` with FR-009 tests and goldens, and Android's grouped rows (FR-007, D89, D92)
- [x] T019 `card-editor: rows like Reminders` with FR-011 tests (D95)
- [x] T020 Built with spec 006's T012 `ui: use the platform's close and save symbols` (FR-012, D96)
- [x] T021 Built with spec 006's T013 `ui: bar buttons on containers and roomier rows` (FR-013, D97)
- [x] T022 `ui: fixes from the Android check` (FR-014, D99), with spec 006's T014
- [ ] T012 Run the screen checklist on an iPhone and an Android phone, together with the device checks left from specs 004 to 006
