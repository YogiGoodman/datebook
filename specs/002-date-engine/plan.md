# 002. Date engine: plan

**Spec:** [spec.md](spec.md)

## Approach

Two small value types and a handful of top-level pure functions in `lib/domain/dates/`. `LocalDate` does all its arithmetic on UTC midnights (`DateTime.utc(y, m, d)`, which Dart normalises across month and year ends), so nothing depends on the process time zone. A local `DateTime` would also work for daylight saving, but not in zones that once skipped a whole day, such as `Pacific/Apia` on 30 December 2011. The occasion model arrives in spec 003, so `countAt` takes plain values here and gets a convenience overload there.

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
  LocalDate addDays(int days);           // LocalDate.fromDateTime(DateTime.utc(year, month, day + days))
  int daysUntil(LocalDate other);        // DateTime.utc(other) .difference(DateTime.utc(this)).inDays
  bool isBefore(LocalDate other);
  bool isAfter(LocalDate other);
  // ==, hashCode, compareTo, toString() as YYYY-MM-DD
}

final class LocalDateTime implements Comparable<LocalDateTime> {
  const LocalDateTime(this.date, this.hour, this.minute); // asserts 0 ≤ hour ≤ 23, 0 ≤ minute ≤ 59
  factory LocalDateTime.fromDateTime(DateTime dateTime);
  final LocalDate date;
  final int hour, minute;
  bool isBefore(LocalDateTime other);
  bool isAfter(LocalDateTime other);
  // ==, hashCode, compareTo, toString() as YYYY-MM-DD HH:mm
}

bool isLeapYear(int year);
int daysInMonth(int year, int month);                  // DateTime.utc(year, month + 1, 0).day
LocalDate occurrenceInYear(int year, int month, int day);
LocalDate nextOccurrence(int month, int day, LocalDate from);
int? countAt({required int? sinceYear, required LocalDate occurrence, required bool isMemorial});

const int earliestYear = 1800;
enum InvalidDateReason { noSuchDay, notALeapYear, yearOutOfRange }
typedef DateValidation = ({bool isValid, InvalidDateReason? reason});
DateValidation validateYearlyDate({required int month, required int day, required LocalDate today, int? year});
```

## Decisions

- No package (not even `package:clock`): the injected `Clock` from spec 001 covers "now", and the domain takes `LocalDate today` as a parameter.
- Earliest year is 1800 (`earliestYear`): old enough for any living person's parents' wedding, and rejects typos like 0196.
- Validation checks the month and day first (against a leap year, so 29 February passes), then the year range, then the leap year, and reports the first failure. A month outside 1 to 12 is `noSuchDay`.

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| Story 1, 1 to 5 | `date_rules_test.dart` | `'S1.n next occurrence: …'` one per scenario |
| Story 1, exhaustive | `date_rules_test.dart` | `'SC-002 every start day from 2024 to 2032 gives the right next date'`, for every month and day, against an oracle that walks the calendar backwards and never calls `nextOccurrence` |
| Story 2, 1 to 4 | `date_rules_test.dart` | `'S2.n count: …'` |
| Story 3, 1 | `local_date_test.dart` | `'S3.1 daysUntil is whole days across a daylight saving change'`, asserted for any zone; CI runs it under `America/Los_Angeles`, whose clocks change on the same day as New York's |
| Story 3, 2 | `local_date_test.dart` | `'S3.2 daysUntil today is 0'` |
| Story 4, 1 to 4 | `date_validation_test.dart` | `'S4.n validation: …'` |
| Edge: centuries | `date_rules_test.dart` | `'2100 is not a leap year and 2000 was'` |

## Risks

- Accidental use of `DateTime` arithmetic elsewhere. Mitigated by the architecture test and the review checklist in the date and time guide.
