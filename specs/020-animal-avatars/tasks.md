# 020. Animal faces for a card: tasks

**Plan:** [plan.md](plan.md)

Each task is a small step that leaves the build green. Tick a task when it lands on `main`.

## Assets

- [x] T001 Sources from Fluent Emoji in `tool/avatars/fluent/` with the licence and commit; `tool/avatars/generate.sh` builds the 21 JPEGs into `assets/avatars/`
- [x] T002 `AnimalFace` with tests for the set, its order, which kinds offer it, and the size budget

## Story 1 and 2 (P1)

- [x] T003 Repository test for `storeFace` (it fails), then `storeFace`
- [x] T004 View model tests for `chooseAnimal` (they fail), then `chooseAnimal`
- [x] T005 Editor tests for the sheet and the grid (they fail), then the sheet, the grid, the tokens and strings; story 5 and spec 018 tests go through the sheet

## Story 3 (P1)

- [x] T006 Licence test (it fails), then `registerLicences` and the bundled notice; decision A36

## Polish

- [x] T007 D132, the design system tokens, the device checks, notes in specs 007 and 018, the roadmap
- [ ] T008 Device check section 3b on an iPhone and an Android phone
