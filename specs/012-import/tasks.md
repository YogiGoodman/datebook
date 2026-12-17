# 012. Import: tasks

**Plan:** [plan.md](plan.md)

Each task is a small step that leaves the build green. `[P]` marks tasks that can be done in parallel with the one before. Tick a task when it lands on `main`.

## First pull request: the readers, the preview and From a file

- [x] T001 Fixtures for every source in FR-002, and the reader tests (they fail)
- [x] T002 `ImportPreview`, the vCard, iCalendar and CSV readers (stories 1.4, 2.5)
- [x] T003 [P] `archive` with its decision, and the `.datebook` reader (stories 2.2 to 2.4)
- [x] T004 The duplicate check (story 1.2)
- [x] T005 `importCards` in one transaction, with circles and photos from `.datebook` (story 1.3, 2.3)
- [x] T006 The preview sheet: tiles, ticks, the count, Add, left-out lines, the empty state
- [x] T007 `file_picker` with its decision; Import in Settings with From a file (story 2.1)

## Second pull request: opening files from outside

- [x] T008 The `.datebook` type and the accepted types on iOS and Android, and opening them into the preview (story 2.1, FR-004)

## Third pull request: Contacts

- [x] T009 `flutter_contacts` with its decision behind `ContactsService`; the contact mapper (stories 1.4, 1.5)
- [x] T010 From Contacts in Settings and on the welcome card, with the declined state (story 1.1, spec 008 story 2)

## Fourth pull request: Calendar

- [x] T011 `device_calendar_plus` with its decision behind `CalendarService`; picking calendars; the calendar mapper (story 3)

## Fifth pull request: Call and Message

- [ ] T012 `people.contact_id`, schema version 2, its migration and test (FR-005, C3)
- [ ] T013 `url_launcher` with its decision; Call and Message on the day (story 4)

## Polish

- [ ] T014 Update the design system, the decision log, the device checks, `docs/setup.md` and the roadmap
- [ ] T015 Run the import checks on an iPhone and an Android phone, with an iCloud and a Google account
