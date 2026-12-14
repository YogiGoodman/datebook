import 'package:datebook/domain/dates/date_rules.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('leap years and month lengths', () {
    test('2100 is not a leap year and 2000 was', () {
      expect(isLeapYear(2000), isTrue);
      expect(isLeapYear(2100), isFalse);
      expect(isLeapYear(1900), isFalse);
      expect(isLeapYear(2028), isTrue);
      expect(isLeapYear(2027), isFalse);
    });

    test('February has 29 days only in leap years', () {
      expect(daysInMonth(2028, 2), 29);
      expect(daysInMonth(2027, 2), 28);
      expect(daysInMonth(2100, 2), 28);
      expect(daysInMonth(2000, 2), 29);
    });

    test('every other month has its usual length', () {
      const lengths = [31, null, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
      for (var month = 1; month <= 12; month++) {
        if (month == 2) continue;
        expect(daysInMonth(2027, month), lengths[month - 1], reason: '$month');
      }
    });
  });

  group('occurrence in a year', () {
    test('29 February falls on 28 February in 2027', () {
      expect(occurrenceInYear(2027, 2, 29), const LocalDate(2027, 2, 28));
    });

    test('29 February stays on 29 February in 2028', () {
      expect(occurrenceInYear(2028, 2, 29), const LocalDate(2028, 2, 29));
    });

    test('a day past the end of the month clamps to the last day', () {
      expect(occurrenceInYear(2027, 4, 31), const LocalDate(2027, 4, 30));
    });
  });

  group('next occurrence', () {
    const today = LocalDate(2026, 12, 14);

    test('S1.1 next occurrence: a birthday today is today', () {
      expect(nextOccurrence(12, 14, today), const LocalDate(2026, 12, 14));
    });

    test('S1.2 next occurrence: a birthday that has passed is next year', () {
      expect(nextOccurrence(12, 10, today), const LocalDate(2027, 12, 10));
    });

    test('S1.3 next occurrence: 29 February is 28 February in 2027', () {
      expect(
        nextOccurrence(2, 29, const LocalDate(2027, 1, 1)),
        const LocalDate(2027, 2, 28),
      );
    });

    test('S1.4 next occurrence: 29 February is 29 February in 2028', () {
      expect(
        nextOccurrence(2, 29, const LocalDate(2028, 1, 1)),
        const LocalDate(2028, 2, 29),
      );
    });

    test('S1.5 next occurrence: 29 February after 1 March 2027 is in 2028', () {
      expect(
        nextOccurrence(2, 29, const LocalDate(2027, 3, 1)),
        const LocalDate(2028, 2, 29),
      );
    });

    test('next occurrence: 29 February on 28 February 2027 is today', () {
      expect(
        nextOccurrence(2, 29, const LocalDate(2027, 2, 28)),
        const LocalDate(2027, 2, 28),
      );
    });

    test('next occurrence: 31 December rolls over to 1 January', () {
      expect(
        nextOccurrence(1, 1, const LocalDate(2026, 12, 31)),
        const LocalDate(2027, 1, 1),
      );
      expect(
        nextOccurrence(12, 31, const LocalDate(2027, 1, 1)),
        const LocalDate(2027, 12, 31),
      );
    });

    test(
      'SC-002 every start day from 2024 to 2032 gives the right next date',
      () {
        const first = LocalDate(2024, 1, 1);
        const last = LocalDate(2032, 12, 31);
        for (var month = 1; month <= 12; month++) {
          for (var day = 1; day <= daysInMonth(2024, month); day++) {
            LocalDate? expected;
            for (
              var date = const LocalDate(2033, 12, 31);
              !date.isBefore(first);
              date = date.addDays(-1)
            ) {
              if (_fallsOn(month, day, date)) expected = date;
              if (date.isAfter(last)) continue;
              final actual = nextOccurrence(month, day, date);
              if (actual != expected) {
                fail('$month-$day from $date: got $actual, expected $expected');
              }
            }
          }
        }
      },
    );
  });

  group('count', () {
    test('S2.1 count: a birthday in 1966 turns 60 in 2026', () {
      expect(
        countAt(
          sinceYear: 1966,
          occurrence: const LocalDate(2026, 12, 10),
          isMemorial: false,
        ),
        60,
      );
    });

    test('S2.2 count: none without a year', () {
      expect(
        countAt(
          sinceYear: null,
          occurrence: const LocalDate(2026, 12, 10),
          isMemorial: false,
        ),
        isNull,
      );
    });

    test('S2.3 count: none in the starting year', () {
      expect(
        countAt(
          sinceYear: 2026,
          occurrence: const LocalDate(2026, 12, 10),
          isMemorial: false,
        ),
        isNull,
      );
    });

    test('S2.4 count: none for an "In memory" date', () {
      expect(
        countAt(
          sinceYear: 1990,
          occurrence: const LocalDate(2026, 12, 10),
          isMemorial: true,
        ),
        isNull,
      );
    });

    test('count: 1 the year after the starting year', () {
      expect(
        countAt(
          sinceYear: 2025,
          occurrence: const LocalDate(2026, 1, 1),
          isMemorial: false,
        ),
        1,
      );
    });

    test('count: follows the occurrence, not today', () {
      final next = nextOccurrence(1, 10, const LocalDate(2026, 12, 20));
      expect(countAt(sinceYear: 1967, occurrence: next, isMemorial: false), 60);
    });
  });
}

/// The guide's 29 February rule, written without [occurrenceInYear].
bool _fallsOn(int month, int day, LocalDate date) {
  if (date.month != month) return false;
  if (date.day == day) return true;
  final leapDayInCommonYear = month == 2 && day == 29 && !isLeapYear(date.year);
  return leapDayInCommonYear && date.day == 28;
}
