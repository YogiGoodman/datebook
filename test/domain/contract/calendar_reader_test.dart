import 'package:datebook/domain/contract/calendar_reader.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

const today = LocalDate(2026, 12, 17);

CalendarEventEntry event(String id, String title, int month, int day) =>
    (eventId: id, title: title, month: month, day: day);

void main() {
  test('S3.1 titles become birthdays, anniversaries and other days', () {
    final preview = readCalendarEvents([
      event('a', "Mum's birthday", 3, 10),
      event('b', 'Sam & Leah’s anniversary', 6, 14),
      event('c', 'In memory of Grandad', 11, 2),
      event('d', 'Diwali party', 10, 20),
    ], today: today);
    expect(
      [
        for (final c in preview.cards)
          '${c.people.map((p) => p.name).join(' & ')} ${c.kind.name} '
              '${c.month}-${c.day} ${c.label}',
      ],
      [
        'Mum birthday 3-10 null',
        'Sam & Leah anniversary 6-14 null',
        'Grandad memorial 11-2 null',
        'Diwali party other 10-20 Diwali party',
      ],
    );
    expect(preview.cards.every((c) => c.year == null), isTrue);
  });

  test('S3.1 an event that occurs twice in the window is one card', () {
    final preview = readCalendarEvents([
      event('a', "Mum's birthday", 1, 2),
      event('a', "Mum's birthday", 1, 2),
    ], today: today);
    expect(preview.cards, hasLength(1));
  });

  test('S3.1 an empty title is left out and counted', () {
    final preview = readCalendarEvents([event('a', ' ', 1, 2)], today: today);
    expect(preview.cards, isEmpty);
    expect(preview.skipped, 1);
  });

  test('012 the Birthdays calendar is not offered', () {
    expect(isBirthdaysCalendar((id: '1', name: 'Birthdays')), isTrue);
    expect(isBirthdaysCalendar((id: '2', name: 'Family')), isFalse);
  });
}
