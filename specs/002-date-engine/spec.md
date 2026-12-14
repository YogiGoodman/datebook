# 002. Date engine

**Status:** Accepted · **Milestone:** M2 · **Depends on:** 001

The pure Dart rules for every date Datebook shows or reminds about: what today is, when an occasion next happens, how old someone turns, how many days are left, and which dates are valid. Every screen and every reminder uses these functions, so they are built and tested first, with no Flutter and no platform code. The [date and time guide](../../docs/guides/date-and-time.md) is the reference for every rule here.

## User stories

### Story 1: The next date is always right (P1)

Whatever day it is, in any year, a person's card shows the right next date for their birthday, including 29 February birthdays.

**Why P1:** a wrong date is the worst bug a date app can have (C4).

**Independent test:** the exhaustive test walks every day from 2024 to 2032.

**Acceptance scenarios**

1. **Given** today is 14 December 2026 and a birthday on 14 December, **when** the next occurrence is computed, **then** it is 14 December 2026 (today).
2. **Given** today is 14 December 2026 and a birthday on 10 December, **when** the next occurrence is computed, **then** it is 10 December 2027.
3. **Given** a birthday on 29 February and today is 1 January 2027, **when** the next occurrence is computed, **then** it is 28 February 2027.
4. **Given** a birthday on 29 February and today is 1 January 2028, **when** the next occurrence is computed, **then** it is 29 February 2028.
5. **Given** today is 1 March 2027 and a birthday on 29 February, **when** the next occurrence is computed, **then** it is 29 February 2028.

### Story 2: Ages and years read correctly (P1)

A card says "turns 60" or "10 years" for the occurrence it shows, and never shows a number for an "In memory" day or when the year is unknown.

**Why P1:** the most visible number on every card.

**Independent test:** unit tests for the count function.

**Acceptance scenarios**

1. **Given** a birthday in 1966 and an occurrence in 2026, **when** the count is computed, **then** it is 60.
2. **Given** a birthday with no year, **when** the count is computed, **then** there is none.
3. **Given** a birth year equal to the occurrence year, **when** the count is computed, **then** there is none.
4. **Given** an "In memory" date with a year, **when** the count is computed for display, **then** there is none.

### Story 3: Days left counts calendar days (P1)

"In 3 days" changes at local midnight and is never off by one across a daylight saving change.

**Acceptance scenarios**

1. **Given** today is 8 March 2027 and the next occurrence is 15 March 2027, **when** days left is computed with the process zone set to `America/New_York` (clocks change on 14 March), **then** it is 7.
2. **Given** the next occurrence is today, **when** days left is computed, **then** it is 0.

### Story 4: Only real dates get in (P2)

The editor and importers reject dates that can't exist, and accept 29 February without a year.

**Acceptance scenarios**

1. **Given** month 2, day 29 and no year, **when** validated, **then** it is valid.
2. **Given** month 2, day 29 and year 1967, **when** validated, **then** it is invalid with reason `notALeapYear`.
3. **Given** month 4, day 31, **when** validated, **then** it is invalid with reason `noSuchDay`.
4. **Given** a year after the current year or before 1800, **when** validated, **then** it is invalid with reason `yearOutOfRange`.

## Edge cases

- Centuries: 2100 is not a leap year; 2000 was.
- 31 December to 1 January rollover.
- A start day that is itself 28 or 29 February.
- Bad imported data with a day past the end of its month clamps to the last day (it never reaches here from the editor).

## Requirements

- **FR-001**: `LocalDate` and `LocalDateTime` MUST be immutable, comparable value types with no time zone (C4).
- **FR-002**: `LocalDate.addDays` and `daysUntil` MUST use calendar arithmetic and give whole days regardless of the process time zone.
- **FR-003**: `nextOccurrence(month, day, from)` MUST return the first occurrence on or after `from`, applying the 29 February rule ([D71](../../docs/reference/ux-decision-log.md#decision-log)).
- **FR-004**: `occurrenceInYear(year, month, day)` MUST place 29 February on 28 February in non-leap years and clamp any other overflow to the month's last day.
- **FR-005**: `countAt(occasion, occurrence)` MUST return the number of years for birthdays, anniversaries and other dates when the year is known and the count is at least 1, and MUST return null for `memorial` ([D70](../../docs/reference/ux-decision-log.md#decision-log)).
- **FR-006**: `validateYearlyDate(month, day, year, today)` MUST return a typed result with the reasons in story 4.
- **FR-007**: Nothing in `lib/domain/dates/` may import Flutter, a plugin, or read the clock (C5).

## Success criteria

- **SC-001**: Every line and branch in `lib/domain/dates/` is covered.
- **SC-002**: The exhaustive test (every day from 1 January 2024 to 31 December 2032) passes under all three CI time zones.
- **SC-003**: The whole date test suite runs in under 2 seconds.

## Out of scope

- Locale formatting of dates (spec 005 and the UI specs use `intl` directly).
- Non-Gregorian calendars.
