# 018. A photo for an anniversary: tasks

**Plan:** [plan.md](plan.md)

Each task is a small step that leaves the build green. Tick a task when it lands on `main`.

## Data

- [x] T001 Migration test for version 2 to 3 (it fails), then `occasions.photo_path`, `from2To3` and `make-migrations`; update the data model page
- [x] T002 `Occasion` and `CardDraft` gain `photoPath`; the card repository reads, writes and deletes it

## Story 1 and 2 (P1)

- [x] T003 Tests for `CardView`'s photo rule and story 1's editor scenarios (they fail), then the rule and the editor's photo target by kind
- [x] T004 Kind change clears the occasion photo on save; circle faces keep people's photos (story 2.3)

## Story 3 (P2)

- [x] T005 Round-trip tests (they fail), then the writer and reader carry an occasion's `photo`; decision A35

## Polish

- [x] T006 D130 in the decision log, spec 007's parked note pointing here, the device checks and the roadmap
