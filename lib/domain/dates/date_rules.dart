import 'package:datebook/domain/dates/local_date.dart';

bool isLeapYear(int year) =>
    year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

int daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

/// Clamps a day past the month's end, so 29 February is 28 February in
/// non-leap years (FR-004, D71).
LocalDate occurrenceInYear(int year, int month, int day) {
  final last = daysInMonth(year, month);
  return LocalDate(year, month, day > last ? last : day);
}

/// The first occurrence on or after [from] (FR-003).
LocalDate nextOccurrence(int month, int day, LocalDate from) {
  final thisYear = occurrenceInYear(from.year, month, day);
  return thisYear.isBefore(from)
      ? occurrenceInYear(from.year + 1, month, day)
      : thisYear;
}

/// Null when the year is unknown, the count is below 1, or the date is
/// "In memory" (FR-005, D70).
int? countAt({
  required int? sinceYear,
  required LocalDate occurrence,
  required bool isMemorial,
}) {
  if (isMemorial || sinceYear == null) return null;
  final count = occurrence.year - sinceYear;
  return count >= 1 ? count : null;
}
