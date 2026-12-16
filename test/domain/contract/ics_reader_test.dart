import 'package:datebook/domain/contract/ics_reader.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

const today = LocalDate(2026, 12, 16);

String calendar(String event) =>
    'BEGIN:VCALENDAR\nBEGIN:VEVENT\n$event\nSUMMARY:Day\nEND:VEVENT\nEND:VCALENDAR';

void main() {
  test('S2.5 29 February and BYMONTHDAY=-1 are 29 February', () {
    for (final event in [
      'DTSTART;VALUE=DATE:20200229\nRRULE:FREQ=YEARLY',
      'DTSTART;VALUE=DATE:20270228\nRRULE:FREQ=YEARLY;BYMONTH=2;BYMONTHDAY=-1',
    ]) {
      final card = readICalendar(calendar(event), today: today).cards.single;
      expect((card.month, card.day), (2, 29));
    }
  });

  test('Apple and Google Calendar exports', () {
    final apple = readICalendar(fixture('apple_calendar.ics'), today: today);
    expect(apple.cards.map((c) => (c.label, c.month, c.day, c.year)), [
      ('Grandad, name day', 6, 23, 1995),
      ('Leap day party', 2, 29, null),
    ]);
    expect(apple.cards.first.kind, OccasionKind.other);
    expect(apple.cards.first.people.single.name, 'Grandad, name day');

    final google = readICalendar(fixture('google_calendar.ics'), today: today);
    expect(google.cards.single.label, startsWith('Lily’s leap birthday'));
    expect(google.cards.single.label, endsWith('at seventy-five octets'));
    expect((google.cards.single.month, google.cards.single.day), (2, 29));
  });

  test('not yearly or not all-day is left out and counted', () {
    expect(
      readICalendar(fixture('apple_calendar.ics'), today: today).skipped,
      2,
    );
    expect(
      readICalendar(fixture('google_calendar.ics'), today: today).skipped,
      1,
    );
  });

  test('anything else is unreadable', () {
    expect(
      readICalendar('BEGIN:VCARD', today: today).problem,
      ImportProblem.unreadable,
    );
  });
}
