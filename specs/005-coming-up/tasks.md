# 005. Coming up: tasks

**Plan:** [plan.md](plan.md)

Each task is a small step that leaves the build green. `[P]` marks tasks that can be done in parallel with the one before. Tick a task when it lands on `main`. The spec is built in four pull requests, marked **PR A** to **PR D**.

## PR A: data for the stack (stories 1 and 5)

- [x] T001 `dates: order cards by next occurrence` (`upcoming`) with FR-004 and story 1.1, 1.4, 1.5 tests
- [x] T002 `domain: watch today across midnight and resumes` (`WatchToday`, `todayProvider`) with story 1.3 tests
- [x] T003 `coming-up: add the view model` (`CardView`, circle marks, `pageFor`, hint flag) with FR-006, FR-007 and story 5 tests
- [x] T004 `routing: read month and card from the coming-up route` with story 5 tests
- [x] T005 `l10n: write the card's words` (`CardWords` and ARB messages) with story 1.2, 1.6 tests

## PR B: the card and shared components (story 1, 4, 6)

- [x] T006 `deps: add cupertino_ui` with decision A20
- [x] T007 `themes: add stack, depth and haptic tokens` (`AppHaptics`, decision log rows D80 to D83)
- [x] T008 `ui: add the date tile, face sphere and circle mark` with goldens
- [x] T009 `ui: add the date card` with pressed, focused and compact-height states, goldens and 200% text
- [x] T010 [P] `ui: add the empty and closing cards` with goldens
- [x] T011 [P] `ui: add page dots and the segmented switch` with goldens
- [x] T012 `ui: size the card from the window` (`cardSize`) with story 6 tests

## PR C: the stack (stories 2 and 4)

- [x] T013 `coming-up: place cards from the page value` (`placeCard`, `paintOrder`, `deckShift`) with FR-001, FR-002, FR-008 tests
- [x] T014 `coming-up: page through the deck` (`CardStack`, semantics, left-pile tap, bounce and stretch, threshold haptic, background tint) with story 2 tests
- [x] T015 `coming-up: lay out the screen` (segmented control, bottom bar, empty card, disabled controls) with FR-005 and story 4.1 tests
- [x] T016 `coming-up: nudge the stack once on first run` with story 4.2 tests

## PR D: back to today (story 3)

- [x] T017 `coming-up: time the riffle` (`RiffleTiming`) with FR-009 tests
- [x] T018 `coming-up: riffle back to today` (overlay, interruption, haptic, Reduce Motion fade, status-bar tap, Coming up tap) with story 3 tests

## Polish

- [x] T019 Update the design system's component table and the roadmap; 005 is marked done when T020 passes
- [ ] T020 Run the screen checklist and the 60fps profile check (SC-003) on an iPhone and an Android phone
