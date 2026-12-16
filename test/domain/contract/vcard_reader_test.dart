import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/contract/vcard_reader.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

const today = LocalDate(2026, 12, 16);

PreviewCard card(
  String name,
  OccasionKind kind,
  int month,
  int day, [
  int? year,
]) => PreviewCard(
  people: [PreviewPerson(name: name)],
  kind: kind,
  month: month,
  day: day,
  year: year,
);

List<PreviewCard> cards(ImportPreview preview) => [
  for (final c in preview.cards)
    c.copyWith(people: [for (final p in c.people) p.copyWith(ref: null)]),
];

void main() {
  test('Apple Contacts: 1604 is no year, X-ABDATE anniversaries', () {
    final preview = readVCard(fixture('apple_contacts.vcf'), today: today);
    expect(cards(preview), [
      card('Priya Shah', OccasionKind.birthday, 8, 12),
      card('Priya Shah', OccasionKind.anniversary, 6, 14, 2014),
      card('Mum Jones', OccasionKind.birthday, 12, 10, 1966),
      card('Lily Leap', OccasionKind.birthday, 2, 29),
    ]);
    expect(preview.skipped, 0);
    expect(preview.problem, isNull);
  });

  test('Google Contacts: --12-10 is no year', () {
    final preview = readVCard(fixture('google_contacts.vcf'), today: today);
    expect(cards(preview), [
      card('Zoë Priest', OccasionKind.birthday, 9, 13),
      card('Sam Okafor', OccasionKind.birthday, 3, 7, 1988),
      card('Sam Okafor', OccasionKind.anniversary, 6, 14, 2016),
    ]);
    expect(preview.skipped, 1, reason: '30 February is left out');
  });

  test('Outlook 2.1: folded, quoted-printable names', () {
    final preview = readVCard(fixture('outlook.vcf'), today: today);
    expect(cards(preview), [
      card('Marie Renée', OccasionKind.birthday, 4, 21, 1975),
      card('Marie Renée', OccasionKind.anniversary, 9, 15, 2001),
    ]);
  });

  test('vCard 4: --0102, an anniversary with a time, escaped commas', () {
    final preview = readVCard(fixture('vcard4.vcf'), today: today);
    expect(cards(preview), [
      card('Kathleen O, Brien', OccasionKind.birthday, 1, 2),
      card('Kathleen O, Brien', OccasionKind.anniversary, 6, 14, 2010),
    ]);
  });

  test("one vCard's dates share a person", () {
    final preview = readVCard(fixture('google_contacts.vcf'), today: today);
    final refs = [for (final c in preview.cards) c.people.single.ref];
    expect(refs[1], refs[2]);
    expect(refs[0], isNot(refs[1]));
  });

  test('a year in the future reads as no year', () {
    final preview = readVCard(
      'BEGIN:VCARD\nFN:Ann\nBDAY:20300105\nEND:VCARD',
      today: today,
    );
    expect(preview.cards.single.year, isNull);
  });

  test('anything else is unreadable', () {
    expect(
      readVCard('name,date\n', today: today).problem,
      ImportProblem.unreadable,
    );
  });
}
