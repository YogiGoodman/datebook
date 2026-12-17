import 'package:datebook/domain/contract/datebook_reader.dart';
import 'package:datebook/domain/contract/import_plan.dart';
import 'package:datebook/domain/contract/vcard_reader.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/builders/builders.dart';
import 'fixtures.dart';

const today = LocalDate(2026, 12, 16);

void main() {
  String Function() ids() {
    var n = 0;
    return () => 'id-${n++}';
  }

  test("one vCard's birthday and anniversary are one person, new colours", () {
    final preview = readVCard(fixture('google_contacts.vcf'), today: today);
    final plan = planImport(
      preview,
      preview.cards,
      peopleColors: [CardColor.peach],
      existingCircles: const [],
      newId: ids(),
    );
    final sam = plan.cards[1].people.single;
    expect(plan.cards[2].people.single, same(sam));
    expect(plan.cards[0].people.single.color, CardColor.coral);
    expect(sam.color, CardColor.butter);
    expect(plan.circles, isEmpty);
  });

  test('A34 people from Contacts take the day-before default', () {
    final preview = readVCard(fixture('google_contacts.vcf'), today: today);
    List<bool> reminds({required bool byDefault}) => [
      for (final card in planImport(
        preview,
        preview.cards,
        peopleColors: const [],
        existingCircles: const [],
        newId: ids(),
        remindByDefault: byDefault,
      ).cards)
        for (final person in card.people) person.remindDayBefore,
    ];

    expect(reminds(byDefault: true), everyElement(isTrue));
    expect(reminds(byDefault: false), everyElement(isFalse));
  });

  test('a .datebook keeps ids, colours and photos, and restores circles', () {
    final preview = readDatebook(
      fixtureBytes('version1.datebook'),
      today: today,
    );
    final plan = planImport(
      preview,
      preview.cards,
      peopleColors: const [],
      existingCircles: [aCircle(id: 'c-other', position: 3)],
      newId: ids(),
      photoNames: {'photos/p-sam.jpg': 'stored.jpg'},
    );
    final sam = plan.cards.first.people.first;
    expect(plan.cards.first.occasion.id, 'o-anniv');
    expect(
      (sam.id, sam.color, sam.photoPath),
      ('p-sam', CardColor.sky, 'stored.jpg'),
    );
    expect(plan.circles.single.circle.position, 4);
    expect(plan.circles.single.memberIds, ['p-sam']);
  });

  test('a circle whose people are all left out is not restored', () {
    final preview = readDatebook(
      fixtureBytes('version1.datebook'),
      today: today,
    );
    final plan = planImport(
      preview,
      const [],
      peopleColors: const [],
      existingCircles: const [],
      newId: ids(),
    );
    expect(plan.circles, isEmpty);
  });
}
