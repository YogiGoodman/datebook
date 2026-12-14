import 'package:datebook/domain/dates/date_rules.dart';
import 'package:datebook/domain/dates/local_date.dart';

const int earliestYear = 1800;

/// [noSuchDay] also covers a month outside 1 to 12.
enum InvalidDateReason { noSuchDay, notALeapYear, yearOutOfRange }

typedef DateValidation = ({bool isValid, InvalidDateReason? reason});

/// Reports the first failure, checking the day, then the year range, then
/// the leap year (FR-006).
DateValidation validateYearlyDate({
  required int month,
  required int day,
  required LocalDate today,
  int? year,
}) {
  const leapYear = 2000;
  if (month < 1 ||
      month > 12 ||
      day < 1 ||
      day > daysInMonth(leapYear, month)) {
    return (isValid: false, reason: InvalidDateReason.noSuchDay);
  }
  if (year == null) return (isValid: true, reason: null);
  if (year < earliestYear || year > today.year) {
    return (isValid: false, reason: InvalidDateReason.yearOutOfRange);
  }
  if (day > daysInMonth(year, month)) {
    return (isValid: false, reason: InvalidDateReason.notALeapYear);
  }
  return (isValid: true, reason: null);
}
