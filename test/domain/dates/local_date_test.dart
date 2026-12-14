import 'package:datebook/domain/dates/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalDate', () {
    test('fromDateTime keeps the calendar date and drops the time', () {
      expect(
        LocalDate.fromDateTime(DateTime(2026, 12, 14, 23, 59, 59)),
        const LocalDate(2026, 12, 14),
      );
    });

    test('dates with the same parts are equal and hash alike', () {
      const a = LocalDate(2026, 12, 14);
      const b = LocalDate(2026, 12, 14);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == const LocalDate(2026, 12, 15), isFalse);
    });

    test('compares by year, then month, then day', () {
      final dates = [
        const LocalDate(2027, 1, 1),
        const LocalDate(2026, 12, 31),
        const LocalDate(2026, 2, 1),
        const LocalDate(2026, 1, 31),
      ]..sort();
      expect(dates, [
        const LocalDate(2026, 1, 31),
        const LocalDate(2026, 2, 1),
        const LocalDate(2026, 12, 31),
        const LocalDate(2027, 1, 1),
      ]);
      expect(
        const LocalDate(2026, 3, 1).compareTo(const LocalDate(2026, 3, 1)),
        0,
      );
    });

    test('isBefore and isAfter are strict', () {
      const day = LocalDate(2026, 12, 14);
      expect(day.isBefore(const LocalDate(2026, 12, 15)), isTrue);
      expect(day.isAfter(const LocalDate(2026, 12, 13)), isTrue);
      expect(day.isBefore(day), isFalse);
      expect(day.isAfter(day), isFalse);
    });

    test('toString is YYYY-MM-DD', () {
      expect(const LocalDate(966, 3, 5).toString(), '0966-03-05');
    });

    test('addDays rolls over months, years and leap days', () {
      expect(
        const LocalDate(2026, 12, 31).addDays(1),
        const LocalDate(2027, 1, 1),
      );
      expect(
        const LocalDate(2028, 2, 28).addDays(1),
        const LocalDate(2028, 2, 29),
      );
      expect(
        const LocalDate(2027, 2, 28).addDays(1),
        const LocalDate(2027, 3, 1),
      );
      expect(
        const LocalDate(2027, 1, 1).addDays(-1),
        const LocalDate(2026, 12, 31),
      );
    });

    test('addDays steps one day across daylight saving changes', () {
      // US clocks change on 14 March and 7 November 2027; UK on 28 March and
      // 31 October. CI runs this under UTC, Pacific/Kiritimati and
      // America/Los_Angeles.
      expect(
        const LocalDate(2027, 3, 13).addDays(1),
        const LocalDate(2027, 3, 14),
      );
      expect(
        const LocalDate(2027, 3, 14).addDays(1),
        const LocalDate(2027, 3, 15),
      );
      expect(
        const LocalDate(2027, 11, 7).addDays(1),
        const LocalDate(2027, 11, 8),
      );
      expect(
        const LocalDate(2027, 3, 1).addDays(30),
        const LocalDate(2027, 3, 31),
      );
    });

    test('daysUntil is whole days across a daylight saving change', () {
      // Story 3, scenario 1.
      expect(
        const LocalDate(2027, 3, 8).daysUntil(const LocalDate(2027, 3, 15)),
        7,
      );
      expect(
        const LocalDate(2027, 10, 30).daysUntil(const LocalDate(2027, 11, 8)),
        9,
      );
    });

    test('daysUntil today is 0', () {
      // Story 3, scenario 2.
      const today = LocalDate(2026, 12, 14);
      expect(today.daysUntil(today), 0);
    });

    test('daysUntil is negative for an earlier date', () {
      expect(
        const LocalDate(2027, 1, 1).daysUntil(const LocalDate(2026, 12, 31)),
        -1,
      );
    });

    test('addDays and daysUntil agree on every day from 2024 to 2032', () {
      const start = LocalDate(2024, 1, 1);
      var day = start;
      var steps = 0;
      while (day.year <= 2032) {
        expect(start.daysUntil(day), steps, reason: '$day');
        day = day.addDays(1);
        steps++;
      }
      // 9 years, 3 of them leap years.
      expect(steps, 9 * 365 + 3);
    });
  });

  group('LocalDateTime', () {
    const date = LocalDate(2026, 12, 25);

    test('fromDateTime keeps the date, hour and minute', () {
      expect(
        LocalDateTime.fromDateTime(DateTime(2026, 12, 25, 9, 5, 30)),
        const LocalDateTime(date, 9, 5),
      );
    });

    test('equal times are equal and hash alike', () {
      const a = LocalDateTime(date, 9, 0);
      const b = LocalDateTime(date, 9, 0);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == const LocalDateTime(date, 9, 1), isFalse);
    });

    test('compares by date, then hour, then minute', () {
      final times = [
        const LocalDateTime(LocalDate(2026, 12, 26), 0, 0),
        const LocalDateTime(date, 9, 30),
        const LocalDateTime(date, 9, 0),
        const LocalDateTime(date, 8, 59),
      ]..sort();
      expect(times, [
        const LocalDateTime(date, 8, 59),
        const LocalDateTime(date, 9, 0),
        const LocalDateTime(date, 9, 30),
        const LocalDateTime(LocalDate(2026, 12, 26), 0, 0),
      ]);
    });

    test('isBefore and isAfter are strict', () {
      const nine = LocalDateTime(date, 9, 0);
      const ten = LocalDateTime(date, 10, 0);
      expect(nine.isBefore(ten), isTrue);
      expect(ten.isAfter(nine), isTrue);
      expect(nine.isBefore(nine), isFalse);
      expect(nine.isAfter(nine), isFalse);
    });

    test('toString is YYYY-MM-DD HH:mm', () {
      expect(const LocalDateTime(date, 9, 5).toString(), '2026-12-25 09:05');
    });
  });
}
