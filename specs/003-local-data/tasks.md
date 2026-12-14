# 003. Local data: tasks

**Plan:** [plan.md](plan.md)

## Setup

- [x] T001 `deps: add freezed, drift, path_provider and uuid`
- [x] T002 `domain: add Person, Occasion, OccasionCard, Circle and CardColor`
- [x] T003 `db: add tables and AppDatabase at schema 1` with the committed schema snapshot and migration harness

## Stories 1 to 4 (P1)

- [x] T004 `data: add CardRepository and its drift implementation` with stories 1 and 2 tests
- [x] T005 `data: delete occasions and people without taking more` with stories 3 and 4 tests
- [x] T006 `testing: add FakeCardRepository and builders` with the shared contract test

## Stories 5 to 7 (P2)

- [x] T007 `data: add CircleRepository` with story 5 tests and its fake
- [x] T008 [P] `data: add SettingsRepository` with story 6 tests and its fake
- [x] T009 `data: stream library counts` with story 7 tests
- [x] T010 `config: provide the database and repositories`

## Polish

- [x] T011 `specs: mark 003 done`
