import 'package:datebook/data/repositories/circle/circle_repository.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/builders/builders.dart';
import '../repositories.dart';

void main() {
  for (final MapEntry(key: name, value: open) in implementations.entries) {
    group(name, () {
      late Repositories repos;
      late CircleRepository circles;
      late Person a;
      late Person b;
      late Person c;

      setUp(() async {
        repos = open();
        circles = repos.circles;
        a = aPerson(name: 'A');
        b = aPerson(name: 'B');
        c = aPerson(name: 'C');
        for (final person in [a, b, c]) {
          await repos.cards.saveCard(anOccasion(), [person]);
        }
      });
      tearDown(() => repos.close());

      test('S5.1 with no circles, nobody has a circle mark', () async {
        expect(await circles.watchCircles().first, isEmpty);
        expect(await circles.watchCirclesByPerson().first, isEmpty);
        expect(await repos.cards.loadCards(), hasLength(3));
      });

      test('S5.2 a new circle keeps its members in order', () async {
        final family = aCircle();

        expect(
          await circles.createCircle(family, [a.id, b.id]),
          isA<Ok<void>>(),
        );

        expect(await circles.watchCircles().first, [family]);
        expect(await circles.watchMemberIds(family.id).first, [a.id, b.id]);
      });

      test('S5.3 setting members replaces them', () async {
        final family = aCircle();
        await circles.createCircle(family, [a.id, b.id]);

        expect(
          await circles.setMembers(family.id, [b.id, c.id]),
          isA<Ok<void>>(),
        );

        expect(await circles.watchMemberIds(family.id).first, [b.id, c.id]);
      });

      test('S5.4 adding a member twice keeps one membership', () async {
        final family = aCircle();
        await circles.createCircle(family, []);

        await circles.addToCircle(a.id, family.id);
        expect(await circles.addToCircle(a.id, family.id), isA<Ok<void>>());

        expect(await circles.watchMemberIds(family.id).first, [a.id]);
      });

      test('a member taken out of a circle keeps their card', () async {
        final family = aCircle();
        await circles.createCircle(family, [a.id, b.id]);

        expect(
          await circles.removeFromCircle(a.id, family.id),
          isA<Ok<void>>(),
        );
        expect(
          await circles.removeFromCircle(a.id, family.id),
          isA<Ok<void>>(),
        );

        expect(await circles.watchMemberIds(family.id).first, [b.id]);
        expect(await repos.cards.loadCards(), hasLength(3));
      });

      test('S5.5 a card saved with a circle puts its person in it', () async {
        final family = aCircle();
        await circles.createCircle(family, [a.id]);
        final mum = aPerson();

        await repos.cards.saveCard(
          anOccasion(),
          [mum],
          joinCircles: {family.id},
        );

        expect(await circles.watchMemberIds(family.id).first, [a.id, mum.id]);
        expect((await circles.watchCirclesByPerson().first)[mum.id], [family]);
      });

      test('D111 saving a card can take its people out of a circle', () async {
        final family = aCircle();
        final mum = aPerson();
        await repos.cards.saveCard(anOccasion(), [mum]);
        await circles.createCircle(family, [a.id, mum.id]);

        await repos.cards.saveCard(
          anOccasion(),
          [mum],
          leaveCircles: {family.id},
        );

        expect(await circles.watchMemberIds(family.id).first, [a.id]);
      });

      test('S4.3 deleting a circle keeps its people and cards', () async {
        final family = aCircle();
        await circles.createCircle(family, [a.id, b.id, c.id]);

        expect(await circles.deleteCircle(family.id), isA<Ok<void>>());

        expect(await circles.watchCircles().first, isEmpty);
        expect(await repos.cards.watchCounts().first, (
          people: 3,
          occasions: 3,
          circles: 0,
        ));
      });

      test('010 updating renames, recolours and replaces members', () async {
        final family = aCircle();
        await circles.createCircle(family, [a.id]);

        expect(
          await circles.updateCircle(
            family.id,
            name: 'Cousins',
            color: CardColor.mint,
            personIds: [b.id, c.id],
          ),
          isA<Ok<void>>(),
        );

        expect(await circles.watchCircles().first, [
          family.copyWith(name: 'Cousins', color: CardColor.mint),
        ]);
        expect(await circles.watchMemberIds(family.id).first, [b.id, c.id]);
      });

      test('010 a failed update changes nothing', () async {
        final family = aCircle();
        await circles.createCircle(family, [a.id]);

        expect(
          await circles.updateCircle(
            family.id,
            name: 'Cousins',
            color: CardColor.mint,
            personIds: ['missing'],
          ),
          isA<Err<void>>(),
        );

        expect(await circles.watchCircles().first, [family]);
        expect(await circles.watchMemberIds(family.id).first, [a.id]);
      });

      test('circles are ordered by position', () async {
        final friends = aCircle(name: 'Friends', position: 1);
        final family = aCircle(position: 0);
        await circles.createCircle(friends, [a.id]);
        await circles.createCircle(family, [a.id]);

        expect(await circles.watchCircles().first, [family, friends]);
        expect((await circles.watchCirclesByPerson().first)[a.id], [
          family,
          friends,
        ]);
      });

      test('deleting a person removes their memberships', () async {
        final family = aCircle();
        await circles.createCircle(family, [a.id, b.id]);

        await repos.cards.deletePerson(a.id);

        expect(await circles.watchMemberIds(family.id).first, [b.id]);
      });

      test('a missing person fails and leaves the members unchanged', () async {
        final family = aCircle();
        await circles.createCircle(family, [a.id]);

        final result = await circles.setMembers(family.id, [b.id, 'missing']);

        expect(result, isA<Err<void>>());
        expect(await circles.watchMemberIds(family.id).first, [a.id]);
      });

      test('a circle id that already exists fails', () async {
        final family = aCircle();
        await circles.createCircle(family, []);

        expect(await circles.createCircle(family, []), isA<Err<void>>());
      });
    });
  }
}
