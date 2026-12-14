import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const today = LocalDate(2026, 12, 14);

  DateValidation validate(int month, int day, [int? year]) =>
      validateYearlyDate(month: month, day: day, year: year, today: today);

  const valid = (isValid: true, reason: null);
  DateValidation invalid(InvalidDateReason reason) =>
      (isValid: false, reason: reason);

  test('validation: 29 February with no year is valid', () {
    // Story 4, scenario 1.
    expect(validate(2, 29), valid);
  });

  test('validation: 29 February 1967 is not a leap year', () {
    // Story 4, scenario 2.
    expect(validate(2, 29, 1967), invalid(InvalidDateReason.notALeapYear));
  });

  test('validation: 29 February 1968 is valid', () {
    expect(validate(2, 29, 1968), valid);
  });

  test('validation: 31 April is no such day', () {
    // Story 4, scenario 3.
    expect(validate(4, 31), invalid(InvalidDateReason.noSuchDay));
    expect(validate(4, 31, 1990), invalid(InvalidDateReason.noSuchDay));
  });

  test('validation: 30 February is no such day', () {
    expect(validate(2, 30), invalid(InvalidDateReason.noSuchDay));
  });

  test('validation: a month or day outside the calendar is no such day', () {
    expect(validate(0, 1), invalid(InvalidDateReason.noSuchDay));
    expect(validate(13, 1), invalid(InvalidDateReason.noSuchDay));
    expect(validate(1, 0), invalid(InvalidDateReason.noSuchDay));
    expect(validate(1, 32), invalid(InvalidDateReason.noSuchDay));
  });

  test('validation: a year after this year is out of range', () {
    // Story 4, scenario 4.
    expect(validate(1, 1, 2027), invalid(InvalidDateReason.yearOutOfRange));
  });

  test('validation: a year before 1800 is out of range', () {
    // Story 4, scenario 4.
    expect(validate(1, 1, 1799), invalid(InvalidDateReason.yearOutOfRange));
    expect(validate(2, 29, 196), invalid(InvalidDateReason.yearOutOfRange));
  });

  test('validation: 1800 and this year are in range', () {
    expect(validate(1, 1, earliestYear), valid);
    expect(validate(12, 31, today.year), valid);
  });
}
