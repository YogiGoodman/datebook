import 'package:datebook/domain/contract/ics_reader.dart';
import 'package:datebook/domain/contract/ics_writer.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_fixture.dart';

void main() {
  final text = writeICalendar(exportSet());

  test('S2.2 one yearly all-day event per date', () {
    expect('BEGIN:VEVENT'.allMatches(text), hasLength(6));
    expect(text, contains('DTSTART;VALUE=DATE:19661210\r\n'));
    expect(text, contains('UID:o-sam@datebook\r\n'));
    expect(text, contains('DTSTAMP:20261217T093005Z\r\n'));
    expect(text, contains("SUMMARY:Sam & Leah's anniversary\r\n"));
    expect(text, contains('SUMMARY:In memory of Grandad\r\n'));
    expect(text, contains("SUMMARY:Sam's Graduation\r\n"));
  });

  test('S2.2 29 February is BYMONTH=2;BYMONTHDAY=-1', () {
    expect(
      'RRULE:FREQ=YEARLY;BYMONTH=2;BYMONTHDAY=-1'.allMatches(text),
      hasLength(1),
    );
    // No year: the next one from 17 December 2026 is in 2027, a common year.
    expect(text, contains('DTSTART;VALUE=DATE:20270228\r\n'));
  });

  test('no year starts at the next occurrence', () {
    expect(text, contains('DTSTART;VALUE=DATE:20270105\r\n'));
    expect(text, contains('DTSTART;VALUE=DATE:20270301\r\n'));
  });

  test('round-trips through the iCalendar reader', () {
    final preview = readICalendar(text, today: exportToday);
    expect(preview.skipped, 0);
    expect(
      [
        for (final c in preview.cards)
          (
            c.people.map((p) => p.name).join(' & '),
            c.kind,
            c.month,
            c.day,
            c.year,
          ),
      ],
      [
        ('Sam', OccasionKind.birthday, 12, 10, 1966),
        ('Leah', OccasionKind.birthday, 2, 29, null),
        ('Sam & Leah', OccasionKind.anniversary, 6, 14, 2016),
        ('Grandad', OccasionKind.memorial, 3, 1, null),
        ("Sam's Graduation", OccasionKind.other, 7, 4, 2020),
        (zoe.name, OccasionKind.birthday, 1, 5, null),
      ],
    );
  });
}
