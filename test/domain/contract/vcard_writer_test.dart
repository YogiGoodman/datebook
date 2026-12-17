import 'package:datebook/domain/contract/vcard_reader.dart';
import 'package:datebook/domain/contract/vcard_writer.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_fixture.dart';

void main() {
  final text = writeVCard(exportSet());

  test('S2.1 one vCard 4 per person, --MMDD with no year', () {
    expect('BEGIN:VCARD'.allMatches(text), hasLength(3));
    expect('VERSION:4.0'.allMatches(text), hasLength(3));
    expect(text, contains('FN:Sam\r\n'));
    expect(text, contains('BDAY:19661210\r\n'));
    expect(text, contains('BDAY:--0229\r\n'));
    expect(text, isNot(contains('Grandad')));
  });

  test('a shared anniversary is on both vCards', () {
    expect('ANNIVERSARY:20160614'.allMatches(text), hasLength(2));
  });

  test('In memory and other days are left out and counted', () {
    expect(vCardLeavesOut(exportSet().cards), 2);
    expect(text, isNot(contains('Graduation')));
  });

  test('long names fold, commas escape', () {
    expect(text, contains(r'FN:Zoë Ångström-Ñuñez\, the 3rd'));
    for (final line in text.split('\r\n')) {
      expect(line.length, lessThanOrEqualTo(75));
    }
  });

  test('round-trips through the vCard reader', () {
    final preview = readVCard(text, today: exportToday);
    expect(preview.skipped, 0);
    expect(
      [
        for (final c in preview.cards)
          (c.people.single.name, c.kind, c.month, c.day, c.year),
      ],
      unorderedEquals([
        ('Sam', OccasionKind.birthday, 12, 10, 1966),
        ('Sam', OccasionKind.anniversary, 6, 14, 2016),
        ('Leah', OccasionKind.birthday, 2, 29, null),
        ('Leah', OccasionKind.anniversary, 6, 14, 2016),
        (zoe.name, OccasionKind.birthday, 1, 5, null),
      ]),
    );
  });
}
