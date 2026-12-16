import 'package:characters/characters.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/person.dart';

/// A date a reader found: kept when its month and day exist, with its year
/// only when the year is one Datebook accepts (so Apple's 1604 placeholder,
/// or a year in the future, reads as no year).
({int month, int day, int? year})? acceptDate({
  required int month,
  required int day,
  required LocalDate today,
  int? year,
}) {
  if (!validateYearlyDate(month: month, day: day, today: today).isValid) {
    return null;
  }
  final withYear =
      year != null &&
      validateYearlyDate(
        month: month,
        day: day,
        today: today,
        year: year,
      ).isValid;
  return (month: month, day: day, year: withYear ? year : null);
}

/// A trimmed name, or null when it is empty or longer than Datebook keeps.
String? acceptName(String? raw) {
  final name = raw?.trim() ?? '';
  if (name.isEmpty || name.characters.length > Person.maxNameLength) {
    return null;
  }
  return name;
}
