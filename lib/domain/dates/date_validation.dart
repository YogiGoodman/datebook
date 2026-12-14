import 'package:datebook/domain/dates/date_rules.dart';
import 'package:datebook/domain/dates/local_date.dart';

/// The earliest starting year a yearly date may have.
///
/// Old enough for any living person's parents' wedding, and it rejects typos
/// such as 0196.
const int earliestYear = 1800;

/// Why a yearly date was rejected.
enum InvalidDateReason {
  /// The month has no such day, such as 31 April, or the month itself is
  /// not 1 to 12.
  noSuchDay,

  /// 29 February with a year that is not a leap year.
  notALeapYear,

  /// The year is before [earliestYear] or after the current year.
  yearOutOfRange,
}

/// The outcome of [validateYearlyDate]: valid, or invalid with one reason.
typedef DateValidation = ({bool isValid, InvalidDateReason? reason});

/// Checks a yearly date from the editor or an importer (FR-006).
///
/// 29 February is valid with no year or with a leap year. The year, when
/// given, must be from [earliestYear] to [today]'s year. Checks run in the
/// order month and day, year range, then leap year, and the first failure is
/// the reason.
DateValidation validateYearlyDate({
  required int month,
  required int day,
  required LocalDate today,
  int? year,
}) {
  // 2000 is a leap year, so every day any year allows passes this check.
  if (month < 1 || month > 12 || day < 1 || day > daysInMonth(2000, month)) {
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
