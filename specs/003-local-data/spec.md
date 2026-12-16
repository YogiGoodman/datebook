# 003. Local data

**Status:** Done · **Milestone:** M2 · **Depends on:** 001, 002

Where Datebook keeps everything: people, their dates, shared anniversaries, "In memory" days, optional circles and a few settings, in one SQLite database on the device. The [data model](../../docs/architecture/data-model.md) is the contract for tables and rules; this spec says what the repositories must do with them.

## User stories

### Story 1: A saved card stays saved (P1)

A person and their birthday are saved, the app is closed, and they are still there when it opens again.

**Why P1:** everything else reads from here.

**Independent test:** repository tests against an in-memory database, plus one integration test that restarts the app.

**Acceptance scenarios**

1. **Given** an empty database, **when** a card is saved for "Mum" with a birthday on 10 December 1966, **then** watching cards emits one card naming Mum with that occasion.
2. **Given** a saved card, **when** the database is closed and reopened from the same file, **then** the card is unchanged.
3. **Given** a saved card, **when** it is saved again with a new name, **then** there is still one person and one card, with the new name.

### Story 2: A couple shares one card (P1)

An anniversary belongs to two people and shows as one card, "Sam & Leah" ([D70](../../docs/reference/ux-decision-log.md#decision-log)).

**Acceptance scenarios**

1. **Given** Sam and Leah, **when** one anniversary is saved for both, **then** watching cards emits one card with both people, Sam first.
2. **Given** Sam has a birthday card and a shared anniversary card, **when** cards are read, **then** there are two cards and Sam appears on both.
3. **Given** the shared anniversary, **when** Leah is deleted, **then** the anniversary card remains with Sam only.

### Story 3: "In memory" is its own kind (P1)

A date for someone who has died is stored as `memorial`, so every screen and reminder can treat it gently.

**Acceptance scenarios**

1. **Given** a card saved with kind `memorial`, **when** it is read back, **then** its kind is `memorial`.

### Story 4: Deleting never takes more than asked (P1)

Deleting a date keeps the person; deleting a person removes only dates nobody else shares; deleting a circle keeps its people (C3).

**Acceptance scenarios**

1. **Given** Mum with a birthday and a name day, **when** the name day is deleted, **then** Mum and her birthday remain.
2. **Given** Mum with only a birthday, **when** Mum is deleted, **then** no card remains for her and no orphan occasion is left.
3. **Given** a circle with three people, **when** the circle is deleted, **then** all three people and their cards remain.

### Story 5: Circles are optional (P2)

Circles can be created, filled and emptied; someone who never uses them sees no difference ([D49](../../docs/reference/ux-decision-log.md#decision-log)).

**Acceptance scenarios**

1. **Given** no circles, **when** the circle marks for cards are watched, **then** the result is empty and cards are unaffected.
2. **Given** people A, B, C, **when** a circle "Family" is created with A and B, **then** it has two members in that order.
3. **Given** "Family" with A and B, **when** its members are set to B and C, **then** it has exactly B and C.
4. **Given** "Family", **when** A is added to it twice, **then** A is a member once.
5. **Given** a new card saved with a circle id, **when** it is read, **then** the person is in that circle, and the person, date and membership were written in one transaction.

### Story 6: Settings have safe defaults (P2)

**Acceptance scenarios**

1. **Given** no stored settings, **when** reminder settings are read, **then** the digest is on at 09:00.
2. **Given** an unreadable stored value, **when** it is read, **then** the default is used.

### Story 7: Empty screens can't go stale (P2)

**Acceptance scenarios**

1. **Given** an empty database, **when** counts are watched, **then** they emit zero people, zero occasions and zero circles, and update as data is added and removed.

## Edge cases

- Saving a card with no people is a programming error (asserted).
- Saving an occasion that fails date validation (spec 002) is rejected with an `Err` before any write.
- A person appears on several cards; editing their name updates every card.
- Unique constraint races: two saves of the same id in quick succession both succeed and leave one row.

## Requirements

- **FR-001**: The database MUST have the tables, columns, keys, indexes and checks in the [data model](../../docs/architecture/data-model.md#tables), at schema version 1.
- **FR-002**: Foreign keys MUST be enabled on every open.
- **FR-003**: The database file MUST live in Application Support on iOS and the files directory on Android, and both MUST be included in OS backup ([D69](../../docs/reference/ux-decision-log.md#decision-log)).
- **FR-004**: `CardRepository` MUST expose `watchCards`, `loadCards`, `watchCounts`, `saveCard`, `savePerson`, `deleteOccasion` and `deletePerson`, each write in one transaction.
- **FR-005**: `CircleRepository` MUST expose `watchCircles`, `watchCirclesByPerson`, `createCircle`, `setMembers`, `addToCircle`, `updateCircle` (added by spec 010) and `deleteCircle` ([v1 plan](../../docs/reference/v1-architecture-plan.md#data-model-circles-are-optional)).
- **FR-006**: `SettingsRepository` MUST expose typed reads and writes for every key in the data model, falling back to defaults.
- **FR-007**: Repositories MUST return domain models from `lib/domain/models/`, never drift row classes.
- **FR-008**: Writes that can fail for a reason outside the code MUST return `Result` (A8).
- **FR-009**: The schema 1 snapshot MUST be committed in `drift_schemas/`, and a migration test harness MUST exist so schema 2 can add its test without new setup (C3).
- **FR-010**: Ids MUST be UUID version 4 strings, generated in the domain layer.

## Key entities

`Person`, `Occasion` (kind `birthday`, `anniversary`, `memorial`, `other`), `OccasionCard` (an occasion with its people in order), `Circle`, `CardColor` (the seven palette names), `ReminderSettings`. See the [data model](../../docs/architecture/data-model.md).

## Success criteria

- **SC-001**: Every repository method and every `Err` path has a test against an in-memory database.
- **SC-002**: Watching 1,000 cards emits within 50ms of a write on the slowest supported test device.

## Out of scope

- Photos on disk (spec 007).
- Import and export (specs 012, 013).
