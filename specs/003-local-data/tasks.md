# 003. Local data: tasks

**Plan:** [plan.md](plan.md)

## Setup

- [ ] T001 `deps: add freezed, drift, path_provider and uuid`
- [ ] T002 `domain: add Person, Occasion, OccasionCard, Circle and CardColor`
- [ ] T003 `db: add tables and AppDatabase at schema 1` with the committed schema snapshot and migration harness

## Stories 1 to 4 (P1)

- [ ] T004 `data: add CardRepository and its drift implementation` with stories 1 and 2 tests
- [ ] T005 `data: delete occasions and people without taking more` with stories 3 and 4 tests
- [ ] T006 `testing: add FakeCardRepository and builders` with the shared contract test

## Stories 5 to 7 (P2)

- [ ] T007 `data: add CircleRepository` with story 5 tests and its fake
- [ ] T008 [P] `data: add SettingsRepository` with story 6 tests and its fake
- [ ] T009 `data: stream library counts` with story 7 tests
- [ ] T010 `config: provide the database and repositories`

## Polish

- [ ] T011 `specs: mark 003 done`
