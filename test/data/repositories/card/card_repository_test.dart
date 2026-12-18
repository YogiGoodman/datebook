import 'dart:async';
import 'dart:io';

import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/utils/result.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/builders/builders.dart';
import '../repositories.dart';

void main() {
  for (final MapEntry(key: name, value: open) in implementations.entries) {
    group(name, () {
      late Repositories repos;
      late CardRepository cards;

      setUp(() {
        repos = open();
        cards = repos.cards;
      });
      tearDown(() => repos.close());

      test('S1.1 a saved card is watched with its person and date', () async {
        final mum = aPerson();
        final birthday = anOccasion();

        expect(await cards.saveCard(birthday, [mum]), isA<Ok<void>>());

        expect(await cards.watchCards().first, [
          OccasionCard(occasion: birthday, people: [mum]),
        ]);
      });

      test('S1.3 saving again updates the card in place', () async {
        final mum = aPerson();
        final birthday = anOccasion();
        await cards.saveCard(birthday, [mum]);

        await cards.saveCard(birthday, [mum.copyWith(name: 'Mother')]);

        final saved = await cards.loadCards();
        expect(saved, hasLength(1));
        expect(saved.single.people.single.name, 'Mother');
        expect((await cards.watchCounts().first).people, 1);
      });

      test('importCards writes everything in one transaction', () async {
        final sam = aPerson(id: 'p-sam', name: 'Sam');
        final leah = aPerson(id: 'p-leah', name: 'Leah');
        final anniversary = OccasionCard(
          occasion: anOccasion(id: 'o-a', kind: OccasionKind.anniversary),
          people: [sam, leah],
        );
        final birthday = OccasionCard(
          occasion: anOccasion(id: 'o-b', month: 2, day: 29, year: null),
          people: [sam],
        );
        final family = aCircle(id: 'c-family', name: 'Family');

        expect(
          await cards.importCards(
            [anniversary, birthday],
            circles: [
              (circle: family, memberIds: ['p-sam']),
            ],
          ),
          isA<Ok<void>>(),
        );

        expect(
          await cards.loadCards(),
          unorderedEquals([anniversary, birthday]),
        );
        expect(await repos.circles.watchCircles().first, [family]);
        expect(await repos.circles.watchMemberIds('c-family').first, ['p-sam']);
      });

      test('a .datebook import updates by id', () async {
        final mum = aPerson(id: 'p-mum', name: 'Mum');
        await cards.saveCard(anOccasion(id: 'o-mum', day: 1), [mum]);

        await cards.importCards([
          OccasionCard(
            occasion: anOccasion(id: 'o-mum', day: 2),
            people: [mum.copyWith(name: 'Mother')],
          ),
        ]);

        final saved = await cards.loadCards();
        expect(saved, hasLength(1));
        expect(saved.single.occasion.day, 2);
        expect(saved.single.people.single.name, 'Mother');
      });

      test('FR-005 a person from Contacts keeps the contact link', () async {
        await cards.importCards([
          OccasionCard(
            occasion: anOccasion(id: 'o-sam'),
            people: [aPerson(id: 'p-sam').copyWith(contactId: 'c-42')],
          ),
        ]);
        final saved = await cards.loadCards();
        expect(saved.single.people.single.contactId, 'c-42');
      });

      test('S2.1 a shared anniversary is one card, Sam first', () async {
        final sam = aPerson(name: 'Sam');
        final leah = aPerson(name: 'Leah');
        final anniversary = anOccasion(kind: OccasionKind.anniversary);

        await cards.saveCard(anniversary, [sam, leah]);

        final saved = await cards.watchCards().first;
        expect(saved.single.people, [sam, leah]);
      });

      test('S2.2 a person is on each of their cards', () async {
        final sam = aPerson(name: 'Sam');
        final leah = aPerson(name: 'Leah');
        await cards.saveCard(anOccasion(month: 3), [sam]);
        await cards.saveCard(
          anOccasion(kind: OccasionKind.anniversary, month: 6),
          [sam, leah],
        );

        final saved = await cards.loadCards();

        expect(saved, hasLength(2));
        expect(saved.every((card) => card.people.contains(sam)), isTrue);
      });

      test('S2.3 deleting one of a couple keeps the shared card', () async {
        final sam = aPerson(name: 'Sam');
        final leah = aPerson(name: 'Leah');
        final anniversary = anOccasion(kind: OccasionKind.anniversary);
        await cards.saveCard(anniversary, [sam, leah]);

        expect(await cards.deletePerson(leah.id), isA<Ok<void>>());

        expect(await cards.loadCards(), [
          OccasionCard(occasion: anniversary, people: [sam]),
        ]);
      });

      test('S3.1 an "In memory" date keeps its kind', () async {
        final memorial = anOccasion(kind: OccasionKind.memorial);
        await cards.saveCard(memorial, [aPerson(name: 'Grandad')]);

        expect(
          (await cards.loadCards()).single.occasion.kind,
          OccasionKind.memorial,
        );
      });

      test(
        'S4.1 deleting a date keeps the person and their other dates',
        () async {
          final mum = aPerson();
          final birthday = anOccasion(month: 12);
          final nameDay = anOccasion(
            kind: OccasionKind.other,
            month: 7,
            year: null,
            label: 'Name day',
          );
          await cards.saveCard(birthday, [mum]);
          await cards.saveCard(nameDay, [mum]);

          expect(await cards.deleteOccasion(nameDay.id), isA<Ok<void>>());

          expect(await cards.loadCards(), [
            OccasionCard(occasion: birthday, people: [mum]),
          ]);
        },
      );

      test("spec 018 an anniversary's photo is kept, and handed back on "
          'delete', () async {
        final sam = aPerson(name: 'Sam');
        final leah = aPerson(name: 'Leah');
        final wedding = anOccasion(kind: OccasionKind.anniversary)
            .copyWith(photoPath: 'us.jpg');
        await cards.saveCard(wedding, [sam, leah]);

        expect((await cards.loadCards()).single.occasion.photoPath, 'us.jpg');
        expect(
          await cards.deleteOccasion(wedding.id),
          isA<Ok<String?>>().having((ok) => ok.value, 'photo', 'us.jpg'),
        );
      });

      test('S4.2 deleting a person leaves no orphan date', () async {
        final mum = aPerson();
        await cards.saveCard(anOccasion(), [mum]);

        await cards.deletePerson(mum.id);

        expect(await cards.loadCards(), isEmpty);
        expect(await cards.watchCounts().first, (
          people: 0,
          occasions: 0,
          circles: 0,
        ));
      });

      test('S7.1 counts start at zero and follow every change', () async {
        final mum = aPerson();
        final counts = StreamIterator(cards.watchCounts().distinct());
        addTearDown(counts.cancel);
        Future<LibraryCounts> next() async {
          await counts.moveNext();
          return counts.current;
        }

        expect(await next(), (people: 0, occasions: 0, circles: 0));
        await cards.saveCard(anOccasion(), [mum]);
        expect(await next(), (people: 1, occasions: 1, circles: 0));
        await repos.circles.createCircle(aCircle(), [mum.id]);
        expect(await next(), (people: 1, occasions: 1, circles: 1));
        await cards.deletePerson(mum.id);
        expect(await next(), (people: 0, occasions: 0, circles: 1));
      });

      test('cards are ordered by month and day', () async {
        final mum = aPerson();
        await cards.saveCard(anOccasion(month: 12, day: 10), [mum]);
        await cards.saveCard(anOccasion(month: 1, day: 31), [mum]);
        await cards.saveCard(anOccasion(month: 1, day: 2), [mum]);

        final dates = [
          for (final card in await cards.loadCards())
            (card.occasion.month, card.occasion.day),
        ];

        expect(dates, [(1, 2), (1, 31), (12, 10)]);
      });

      test('an invalid date is rejected before anything is written', () async {
        final result = await cards.saveCard(
          anOccasion(month: 2, day: 29, year: 1967),
          [aPerson()],
        );

        expect(
          result,
          isA<Err<void>>().having(
            (err) => (err.error as InvalidOccasion).reason,
            'reason',
            InvalidDateReason.notALeapYear,
          ),
        );
        expect(await cards.watchCounts().first, (
          people: 0,
          occasions: 0,
          circles: 0,
        ));
      });

      test('a card for a missing circle is not written at all', () async {
        final result = await cards.saveCard(
          anOccasion(),
          [aPerson()],
          joinCircles: {'missing'},
        );

        expect(result, isA<Err<void>>());
        expect(await cards.loadCards(), isEmpty);
      });

      test('renaming a person updates every card they are on', () async {
        final sam = aPerson(name: 'Sam');
        await cards.saveCard(anOccasion(month: 3), [sam]);
        await cards.saveCard(anOccasion(month: 6), [sam, aPerson()]);

        await cards.savePerson(sam.copyWith(name: 'Samuel'));

        final names = [
          for (final card in await cards.loadCards()) card.people.first.name,
        ];
        expect(names, ['Samuel', 'Samuel']);
      });

      test('two saves of the same card at once leave one card', () async {
        final mum = aPerson();
        final birthday = anOccasion();

        final results = await Future.wait([
          cards.saveCard(birthday, [mum]),
          cards.saveCard(birthday, [mum]),
        ]);

        expect(results, everyElement(isA<Ok<void>>()));
        expect(await cards.loadCards(), hasLength(1));
      });

      test('a card reminds the day before if any of its people do', () async {
        await cards.saveCard(anOccasion(), [
          aPerson(),
          aPerson(remindDayBefore: true),
        ]);

        expect((await cards.loadCards()).single.remindDayBefore, isTrue);
      });
    });
  }

  test('S1.2 a saved card survives closing and reopening the file', () async {
    final dir = await Directory.systemTemp.createTemp('datebook');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/datebook.sqlite');
    final mum = aPerson();
    final birthday = anOccasion();

    final first = openDrift(NativeDatabase(file));
    await first.cards.saveCard(birthday, [mum]);
    await first.close();
    final second = openDrift(NativeDatabase(file));
    addTearDown(second.close);

    expect(await second.cards.loadCards(), [
      OccasionCard(occasion: birthday, people: [mum]),
    ]);
  });
}
