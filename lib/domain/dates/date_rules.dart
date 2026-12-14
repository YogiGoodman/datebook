import 'package:datebook/domain/dates/local_date.dart';

/// Whether [year] is a leap year in the Gregorian calendar: every fourth
/// year, except centuries not divisible by 400.
bool isLeapYear(int year) =>
    year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

/// The number of days in [month] of [year].
int daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

/// The date a yearly [month] and [day] falls on in [year] (FR-004).
///
/// 29 February falls on 28 February in non-leap years (D71). Any other day
/// past the end of the month, which only bad imported data can hold, clamps
/// to the month's last day by the same rule.
LocalDate occurrenceInYear(int year, int month, int day) {
  final last = daysInMonth(year, month);
  return LocalDate(year, month, day > last ? last : day);
}

/// The first occurrence of a yearly [month] and [day] on or after [from]
/// (FR-003). An occasion that falls on [from] is today's, not next year's.
LocalDate nextOccurrence(int month, int day, LocalDate from) {
  final thisYear = occurrenceInYear(from.year, month, day);
  return thisYear.isBefore(from)
      ? occurrenceInYear(from.year + 1, month, day)
      : thisYear;
}

/// The age or number of years shown for an [occurrence] of a yearly date
/// that began in [sinceYear] (FR-005).
///
/// Null when the year is unknown, when the count would be less than 1, and
/// always for "In memory" dates ([isMemorial]), which never show a number
/// (D70).
int? countAt({
  required int? sinceYear,
  required LocalDate occurrence,
  required bool isMemorial,
}) {
  if (isMemorial || sinceYear == null) return null;
  final count = occurrence.year - sinceYear;
  return count >= 1 ? count : null;
}
