# 013. Export: tasks

**Plan:** [plan.md](plan.md)

Each task is a small step that leaves the build green. `[P]` marks tasks that can be done in parallel with the one before. Tick a task when it lands on `main`.

## First pull request: the writers

- [x] T001 Writer tests for every story 1 and 2 scenario, round-tripping through spec 012's readers (they fail)
- [x] T002 `ExportSet`, folding and escaping in `content_lines.dart`
- [x] T003 The `.datebook` writer (story 1, FR-002)
- [x] T004 [P] The vCard writer (story 2.1)
- [x] T005 [P] The iCalendar writer, and "In memory of" in the title rule (story 2.2)
- [x] T006 [P] The CSV writer, and couples in the CSV reader (story 2.3)

## Second pull request: the sheet and the share sheet

- [ ] T007 share_plus with decision A30, behind `ShareService` with a fake
- [ ] T008 The `ExportSet` from the cards, circles and photos, with `PhotoRepository.read`
- [ ] T009 Import's grid, Select all and bottom bar as shared widgets
- [ ] T010 The format choice from Settings, the export sheet, the circle filters, Include photos and Export (journey 8, story 3, FR-003)
- [ ] T011 Device checks for export on iPhone, iPad and Android
