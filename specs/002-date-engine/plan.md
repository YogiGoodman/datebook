# 002. Date engine: plan

**Spec:** [spec.md](spec.md)

## Approach

Two small value types and a handful of top-level pure functions in `lib/domain/dates/`. `LocalDate` normalises through `DateTime(y, m, d)` (local, which Dart normalises across month ends) and compares days through `DateTime.utc`, so neither ever depends on the process time zone's daylight saving. The occasion model arrives in spec 003, so `countAt` takes plain values here and gets a convenience overload there.

## Files

| File | What it holds |
|---|---|
| `lib/domain/dates/local_date.dart` | `LocalDate`, `LocalDateTime` |
| `lib/domain/dates/date_rules.dart` | `isLeapYear`, `daysInMonth`, `occurrenceInYear`, `nextOccurrence`, `countAt` |
| `lib/domain/dates/date_validation.dart` | `validateYearlyDate`, `DateValidation`, `InvalidDateReason` |
| `test/domain/dates/local_date_test.dart` | Construction, comparison, `addDays`, `daysUntil` |
| `test/domain/dates/date_rules_test.dart` | Stories 1 to 3 and the exhaustive walk |
| `test/domain/dates/date_validation_test.dart` | Story 4 |

## Types and signatures

```dart
final class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day); // asserts 1 ≤ month ≤ 12, 1 ≤ day ≤ 31
  factory LocalDate.fromDateTime(DateTime dateTime); // takes y, m, d only
  final int year, month, day;
  LocalDate addDays(int days);           // LocalDate.fromDateTime(DateTime(year, month, day + days))
  int daysUntil(LocalDate other);        // DateTime.utc(other) .difference(DateTime.utc(this)).inDays
  bool isBefore(LocalDate other);
  bool isAfter(LocalDate other);
  // ==, hashCode, compareTo, toString() as YYYY-MM-DD
}

final class LocalDateTime implements Comparable<LocalDateTime> {
  const LocalDateTime(this.date, this.hour, this.minute);
  factory LocalDateTime.fromDateTime(DateTime dateTime);
  final LocalDate date;
  final int hour, minute;
  bool isAfter(LocalDateTime other);
  // ==, hashCode, compareTo, toString() as YYYY-MM-DD HH:mm
}

bool isLeapYear(int year);
int daysInMonth(int year, int month);                  // DateTime.utc(year, month + 1, 0).day
LocalDate occurrenceInYear(int year, int month, int day);
LocalDate nextOccurrence(int month, int day, LocalDate from);
int? countAt({required int? sinceYear, required LocalDate occurrence, required bool isMemorial});

enum InvalidDateReason { noSuchDay, notALeapYear, yearOutOfRange }
typedef DateValidation = ({bool isValid, InvalidDateReason? reason});
DateValidation validateYearlyDate({required int month, required int day, int? year, required LocalDate today});
```

## Decisions

- No package (not even `package:clock`): the injected `Clock` from spec 001 covers "now", and the domain takes `LocalDate today` as a parameter.
- Earliest year is 1800: old enough for any living person's parents' wedding, and rejects typos like 0196.

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| Story 1, 1 to 5 | `date_rules_test.dart` | `'next occurrence: …'` one per scenario |
| Story 1, exhaustive | `date_rules_test.dart` | `'every start day from 2024 to 2032 gives a valid next date'` |
| Story 2, 1 to 4 | `date_rules_test.dart` | `'count: …'` |
| Story 3, 1 | `local_date_test.dart` | `'daysUntil is whole days across a daylight saving change'`, run under `TZ=America/New_York` in CI and asserted for any zone |
| Story 3, 2 | `local_date_test.dart` | `'daysUntil today is 0'` |
| Story 4, 1 to 4 | `date_validation_test.dart` | `'validation: …'` |
| Edge: centuries | `date_rules_test.dart` | `'2100 is not a leap year and 2000 was'` |

## Risks

- Accidental use of `DateTime` arithmetic elsewhere. Mitigated by the architecture test and the review checklist in the date and time guide.
