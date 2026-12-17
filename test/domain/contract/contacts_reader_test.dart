import 'package:datebook/domain/contract/contacts_reader.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

const today = LocalDate(2026, 12, 17);

ContactEntry contact(
  String id,
  String name, {
  List<ContactDate> dates = const [],
  List<String> partners = const [],
}) => (id: id, name: name, dates: dates, partners: partners);

ContactDate birthday(int month, int day, [int? year]) =>
    (kind: OccasionKind.birthday, month: month, day: day, year: year);

ContactDate anniversary(int month, int day, [int? year]) =>
    (kind: OccasionKind.anniversary, month: month, day: day, year: year);

List<(String, OccasionKind, int, int, int?)> shape(ImportPreview preview) => [
  for (final c in preview.cards)
    (
      [for (final p in c.people) '${p.name}:${p.contactId}'].join(' & '),
      c.kind,
      c.month,
      c.day,
      c.year,
    ),
];

void main() {
  test('S1.2 each birthday and anniversary is a card, kept to its contact', () {
    final preview = readContacts([
      contact('1', 'Priya Shah', dates: [birthday(8, 12, 1990)]),
      contact('2', 'Mum', dates: [birthday(12, 10), anniversary(6, 14, 1988)]),
      contact('3', 'No dates'),
    ], today: today);
    expect(shape(preview), [
      ('Priya Shah:1', OccasionKind.birthday, 8, 12, 1990),
      ('Mum:2', OccasionKind.birthday, 12, 10, null),
      ('Mum:2', OccasionKind.anniversary, 6, 14, 1988),
    ]);
    expect(
      preview.cards[1].people.single.ref,
      preview.cards[2].people.single.ref,
    );
    expect(preview.skipped, 0);
  });

  test('S1.4 Apple\'s 1604 and a future year read as no year', () {
    final preview = readContacts([
      contact('1', 'Ann', dates: [birthday(3, 4, 1604)]),
      contact('2', 'Ben', dates: [birthday(3, 5, 2031)]),
    ], today: today);
    expect([for (final c in preview.cards) c.year], [null, null]);
  });

  test('S1.4 a date that does not exist or an empty name is left out', () {
    final preview = readContacts([
      contact('1', 'Ann', dates: [birthday(2, 30)]),
      contact('2', '  ', dates: [birthday(3, 5)]),
    ], today: today);
    expect(preview.cards, isEmpty);
    expect(preview.skipped, 2);
  });

  test('S1.5 partners on the same anniversary make one shared card', () {
    final preview = readContacts([
      contact(
        '1',
        'Sam Lee',
        dates: [anniversary(6, 14, 2014)],
        partners: ['Leah Lee'],
      ),
      contact('2', 'Leah Lee', dates: [anniversary(6, 14)]),
      contact('3', 'Ravi', dates: [anniversary(9, 1)], partners: ['Mina']),
      contact('4', 'Mina', dates: [anniversary(9, 2)]),
    ], today: today);
    expect(shape(preview), [
      ('Sam Lee:1 & Leah Lee:2', OccasionKind.anniversary, 6, 14, 2014),
      ('Ravi:3', OccasionKind.anniversary, 9, 1, null),
      ('Mina:4', OccasionKind.anniversary, 9, 2, null),
    ]);
  });

  test('S1.5 a partner named the other way round, in another case, pairs', () {
    final preview = readContacts([
      contact('1', 'Sam', dates: [anniversary(6, 14)]),
      contact('2', 'Leah', dates: [anniversary(6, 14)], partners: ['sam']),
    ], today: today);
    expect(shape(preview), [
      ('Sam:1 & Leah:2', OccasionKind.anniversary, 6, 14, null),
    ]);
  });
}
