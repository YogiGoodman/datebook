import 'package:datebook/domain/contract/datebook_reader.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

const today = LocalDate(2026, 12, 16);

void main() {
  final preview = readDatebook(fixtureBytes('version1.datebook'), today: today);

  test('S2.2 ids are kept', () {
    final anniversary = preview.cards.first;
    expect(anniversary.occasionId, 'o-anniv');
    expect(anniversary.kind, OccasionKind.anniversary);
    expect(anniversary.year, 2016);
    expect([for (final p in anniversary.people) p.id], ['p-sam', 'p-leah']);
    final sam = anniversary.people.first;
    expect(sam.color, CardColor.sky);
    expect(sam.notes, 'Likes jazz');
    expect(sam.remindDayBefore, isTrue);
    expect(sam.photo, 'photos/p-sam.jpg');
    expect(preview.photos['photos/p-sam.jpg'], [0xFF, 0xD8, 0xFF, 0xD9]);
    expect((preview.cards[1].month, preview.cards[1].day), (2, 29));
    expect(preview.skipped, 1, reason: '30 February is left out');
  });

  test('S2.3 circles come with it', () {
    expect(preview.circles, [
      const PreviewCircle(
        id: 'c-family',
        name: 'Family',
        color: CardColor.peach,
        memberIds: ['p-sam'],
      ),
    ]);
  });

  test('S2.4 a newer major version is refused with the app version', () {
    final newer = readDatebook(fixtureBytes('version2.datebook'), today: today);
    expect(newer.problem, ImportProblem.newerVersion);
    expect(newer.appVersion, '2.3.0');
    expect(newer.cards, isEmpty);
  });

  test('unknown fields are ignored, not refused', () {
    expect(preview.problem, isNull);
    expect(preview.cards, hasLength(2));
  });

  test('anything else is unreadable', () {
    expect(
      readDatebook([1, 2, 3], today: today).problem,
      ImportProblem.unreadable,
    );
  });
}
