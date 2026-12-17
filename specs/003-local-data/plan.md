# 003. Local data: plan

**Spec:** [spec.md](spec.md)

## Approach

Domain models with freezed, a drift database with one file per table, and three repositories behind abstract interfaces: cards (people, occasions and their links), circles, and settings. The card repository's `saveCard` may also write one circle membership, because the spec needs person, date and membership in one transaction; that is the only place a repository touches another repository's table, and it does it through the shared database, not by calling the other repository.

## Packages

```sh
flutter pub add freezed_annotation drift drift_flutter path_provider uuid
flutter pub add dev:freezed dev:drift_dev
```

`uuid` and `path_provider` are recorded in [decision A17](../../docs/architecture/decisions.md#a17-path_provider-and-uuid-for-storage-location-and-ids).

## Files

| File | What it holds |
|---|---|
| `lib/domain/models/card_color.dart` | `enum CardColor { peach, butter, sage, mint, sky, lilac, rose }` (twelve since D125) |
| `lib/domain/models/person.dart` | freezed `Person(id, name, color, photoPath?, notes?, remindDayBefore = false)` |
| `lib/domain/models/occasion.dart` | `enum OccasionKind { birthday, anniversary, memorial, other }`; freezed `Occasion(id, kind, month, day, year?, label?)` |
| `lib/domain/models/occasion_card.dart` | freezed `OccasionCard(occasion, people)` with `remindDayBefore` (any person) |
| `lib/domain/models/circle.dart` | freezed `Circle(id, name, color, position)` |
| `lib/domain/models/ids.dart` | `String newId()` (UUID v4) |
| `lib/domain/reminders/reminder_settings.dart` | freezed `ReminderSettings(digestEnabled = true, hour = 9, minute = 0, leadDays = 7, horizonMonths = 12, maxPending = 64)` |
| `lib/data/database/tables/*.dart` | `People`, `Occasions`, `OccasionPeople`, `Circles`, `CircleMembers`, `Settings`, with `@DataClassName('PersonRow')` and so on |
| `lib/data/database/app_database.dart` | `@DriftDatabase`, `schemaVersion = 1`, `onCreate` creates tables and the two `person_id` indexes, `beforeOpen` runs `PRAGMA foreign_keys = ON`; `AppDatabase.onDevice()` uses `driftDatabase(name: 'datebook', native: DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory))` |
| `lib/data/repositories/card/card_repository.dart` and `card_repository_drift.dart` | Below |
| `lib/data/repositories/circle/circle_repository.dart` and `circle_repository_drift.dart` | Below |
| `lib/data/repositories/settings/settings_repository.dart` and `settings_repository_drift.dart` | Below |
| `lib/config/dependencies.dart` | `appDatabaseProvider`, `cardRepositoryProvider`, `circleRepositoryProvider`, `settingsRepositoryProvider` |
| `build.yaml` | Points `drift_dev` at the database, `drift_schemas/` and `test/data/database/` |
| `drift_schemas/default/drift_schema_v1.json` | From `dart run drift_dev make-migrations` |
| `testing/fakes/fake_library.dart` | The in-memory tables the three fakes share, with the database's cascades and foreign keys |
| `testing/fakes/fake_card_repository.dart` and the other two | In-memory fakes with the same behaviour |
| `testing/builders/builders.dart` | `aPerson`, `anOccasion`, `aCircle` |
| `test/data/repositories/repositories.dart` | Opens all three repositories on drift (`NativeDatabase.memory()`) or on the fakes |
| `test/data/repositories/{card,circle,settings}/*_repository_test.dart` | Every test runs against both, so the fakes behave like the real thing (A15) |
| `test/data/database/default/generated/` | Schema helpers from `dart run drift_dev schema generate`, committed like the snapshots |
| `test/data/database/default/migration_test.dart` | Checks the tables against the newest snapshot, and migrates between every pair of versions once there are two |

## Types and signatures

```dart
typedef LibraryCounts = ({int people, int occasions, int circles});

abstract interface class CardRepository {
  Stream<List<OccasionCard>> watchCards();          // ordered by month, day, occasion id; people by position
  Future<List<OccasionCard>> loadCards();
  Stream<LibraryCounts> watchCounts();
  Future<Result<void>> saveCard(Occasion occasion, List<Person> people, {String? circleId});
  Future<Result<void>> savePerson(Person person);
  Future<Result<void>> deleteOccasion(String occasionId);
  Future<Result<void>> deletePerson(String personId); // also deletes occasions left with nobody
}

abstract interface class CircleRepository {
  Stream<List<Circle>> watchCircles();                       // by position
  Stream<Map<String, List<Circle>>> watchCirclesByPerson();  // person id to circles, by position
  Stream<List<String>> watchMemberIds(String circleId);    // by position in the circle
  Future<Result<void>> createCircle(Circle circle, List<String> memberIds);
  Future<Result<void>> setMembers(String circleId, List<String> personIds);
  Future<Result<void>> addToCircle(String personId, String circleId); // no-op if already a member
  Future<Result<void>> deleteCircle(String circleId);
}

abstract interface class SettingsRepository {
  Stream<ReminderSettings> watchReminderSettings();
  Future<ReminderSettings> loadReminderSettings();
  Future<Result<void>> saveReminderSettings(ReminderSettings settings);
  Future<bool> readFlag(SettingsFlag flag);           // hint.pagingSeen, notifications.explained
  Future<Result<void>> writeFlag(SettingsFlag flag, {required bool value});
}
```

`saveCard` validates the occasion with `validateYearlyDate` (spec 002), using today from the injected `Clock`, and returns `Err(InvalidOccasion(reason))` without writing if it fails. Inside its transaction it upserts each person, upserts the occasion, replaces that occasion's `occasion_people` rows with the given order, and inserts the membership with `insertOrIgnore` when `circleId` is given.

`deletePerson` deletes the person (cascades remove their links), then runs `DELETE FROM occasions WHERE id NOT IN (SELECT occasion_id FROM occasion_people)` in the same transaction and tells drift's streams that both tables changed.

`watchMemberIds` is not in the v1 plan's interface; story 5 needs a way to read a circle's members in order, and the circles screen will need the same.

## Test plan

| Scenario | Test file |
|---|---|
| Stories 1 to 4, 7 | `card/card_repository_test.dart`; `S1.2` reopens a temporary database file (drift only) |
| Story 4 scenario 3, story 5 | `circle/circle_repository_test.dart` |
| Story 6 | `settings/settings_repository_test.dart` |
| FR-009 | `test/data/database/default/migration_test.dart`: `'FR-009 the tables match the newest snapshot'` |
| FR-010 | `test/domain/models/ids_test.dart` |
| Fakes behave like the real thing | Every repository test runs against drift and the fakes |
| SC-002 | Measured by hand: 1,000 cards re-emit within 8ms (median) of a write in debug mode on the development machine. Checked on the slowest device before release |

Story 1's restart test on a device waits for the first `integration_test/` journey.

## Risks

- **Drift query shape for cards.** One joined query grouped in Dart; if it is slow at 1,000 cards (SC-002), add a covering index rather than caching.
