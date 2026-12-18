import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:datebook/domain/contract/datebook_reader.dart';
import 'package:datebook/domain/contract/datebook_writer.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_fixture.dart';

void main() {
  test('S1.2 round-trips every person, date, circle, colour, photo and note '
      'with the same ids', () {
    final preview = readDatebook(
      writeDatebook(exportSet()),
      today: exportToday,
    );
    expect(preview.problem, isNull);
    expect(preview.skipped, 0);
    expect(preview.cards.map((c) => c.occasionId), [
      'o-sam',
      'o-leap',
      'o-wed',
      'o-gd',
      'o-grad',
      'o-zoe',
    ]);
    final wedding = preview.cards[2];
    expect(wedding.kind, OccasionKind.anniversary);
    expect(wedding.people.map((p) => p.id), ['p-sam', 'p-leah']);
    expect((wedding.month, wedding.day, wedding.year), (6, 14, 2016));
    expect(wedding.photo, 'photos/o-wed.jpeg');
    expect(preview.photos['photos/o-wed.jpeg'], [5, 6]);
    expect(preview.cards.first.photo, isNull);
    final leap = preview.cards[1];
    expect((leap.month, leap.day, leap.year), (2, 29, null));
    expect(preview.cards[3].kind, OccasionKind.memorial);
    expect(preview.cards[4].label, 'Graduation');

    final samBack = preview.cards.first.people.single;
    expect(samBack.name, 'Sam');
    expect(samBack.color, CardColor.sky);
    expect(samBack.notes, 'Likes jazz, and "blue" notes');
    expect(samBack.remindDayBefore, isTrue);
    expect(samBack.photo, 'photos/p-sam.png');
    expect(preview.photos['photos/p-sam.png'], [1, 2, 3, 4]);
    expect(preview.cards.last.people.single.name, zoe.name);
  });

  test('a circle keeps only exported people; an empty one is left out', () {
    final preview = readDatebook(
      writeDatebook(exportSet()),
      today: exportToday,
    );
    expect(preview.circles.map((c) => (c.id, c.name, c.memberIds.join(','))), [
      ('c-fam', 'Family', 'p-sam,p-leah'),
      ('c-work', 'Work, old', 'p-sam'),
    ]);
  });

  test('FR-002 exportedAt is UTC with Z, the only instant', () {
    final zip = ZipDecoder().decodeBytes(
      writeDatebook(
        exportSet(at: DateTime.utc(2026, 12, 17, 9, 30, 5).toLocal()),
      ),
    );
    final text = utf8.decode(zip.findFile('datebook.json')!.content);
    final json = jsonDecode(text) as Map<String, Object?>;
    expect(json['exportedAt'], '2026-12-17T09:30:05Z');
    expect(json['formatVersion'], datebookFormatVersion);
    expect(json['appVersion'], '1.0.0');
    expect(RegExp(r'\d{2}:\d{2}:\d{2}').allMatches(text), hasLength(1));
  });

  test('names the file by today', () {
    expect(
      exportSet().fileName(ExportFormat.datebook),
      'datebook-2026-12-17.datebook',
    );
  });
}
