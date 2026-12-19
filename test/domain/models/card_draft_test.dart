import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/card_draft.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';

const draft = CardDraft(
  occasionId: 'o1',
  people: [DraftPerson(id: 'p1', name: 'Mum')],
  kind: OccasionKind.birthday,
  color: CardColor.sage,
  month: 12,
  day: 10,
);

void main() {
  group('leastUsedColor (FR-003)', () {
    test('nothing taken is the first colour', () {
      expect(leastUsedColor([]), CardColor.peach);
    });

    test('the least used wins', () {
      expect(
        leastUsedColor([
          for (final color in CardColor.values)
            if (color != CardColor.sky) color,
        ]),
        CardColor.sky,
      );
    });

    test('ties go in palette order', () {
      expect(
        leastUsedColor([CardColor.peach, CardColor.peach, CardColor.coral]),
        CardColor.butter,
      );
      expect(
        leastUsedColor([...CardColor.values, CardColor.peach]),
        CardColor.coral,
      );
    });
  });

  group('isComplete (story 1.2)', () {
    test('a name and a month and day', () {
      expect(draft.isComplete, isTrue);
    });

    test('no name, a blank name or no date is incomplete', () {
      expect(draft.copyWith(people: const []).isComplete, isFalse);
      expect(
        draft
            .copyWith(
              people: const [DraftPerson(id: 'p1', name: '  ')],
            )
            .isComplete,
        isFalse,
      );
      expect(draft.copyWith(month: null).isComplete, isFalse);
      expect(draft.copyWith(day: null).isComplete, isFalse);
    });

    test('an anniversary needs both names', () {
      expect(
        draft
            .copyWith(
              people: const [
                DraftPerson(id: 'p1', name: 'Sam'),
                DraftPerson(id: 'p2', name: ''),
              ],
            )
            .isComplete,
        isFalse,
      );
    });

    test('an other date needs a label', () {
      final other = draft.copyWith(kind: OccasionKind.other);
      expect(other.isComplete, isFalse);
      expect(other.copyWith(label: ' ').isComplete, isFalse);
      expect(other.copyWith(label: 'Name day').isComplete, isTrue);
    });
  });

  test('toOccasion keeps a label only for other dates', () {
    expect(
      draft.copyWith(year: 1960, label: 'x').toOccasion(),
      const Occasion(
        id: 'o1',
        kind: OccasionKind.birthday,
        month: 12,
        day: 10,
        year: 1960,
      ),
    );
    expect(
      draft
          .copyWith(kind: OccasionKind.other, label: ' Name day ')
          .toOccasion()
          .label,
      'Name day',
    );
  });

  group('toPeople', () {
    test('a new person takes the name, colour and nudge', () {
      final people = draft
          .copyWith(remindDayBefore: true)
          .toPeople({}, newColor: CardColor.rose);

      expect(people, [
        const Person(
          id: 'p1',
          name: 'Mum',
          color: CardColor.sage,
          remindDayBefore: true,
        ),
      ]);
    });

    test('the photo is the draft\'s, so it can change', () {
      final people = draft
          .copyWith(
            people: const [
              DraftPerson(id: 'p1', name: 'Mum', photoPath: 'new.jpg'),
            ],
          )
          .toPeople({
            'p1': const Person(
              id: 'p1',
              name: 'Mum',
              color: CardColor.peach,
              photoPath: 'old.jpg',
            ),
          }, newColor: CardColor.rose);

      expect(people.single.photoPath, 'new.jpg');
    });

    test('S1.4 the contact link is the draft\'s, so it can be set, changed '
        'or removed (spec 019 FR-003)', () {
      Person saved(String? contactId) => draft
          .copyWith(
            people: [DraftPerson(id: 'p1', name: 'Mum', contactId: contactId)],
          )
          .toPeople({
            'p1': const Person(
              id: 'p1',
              name: 'Mum',
              color: CardColor.peach,
              contactId: 'old',
            ),
          }, newColor: CardColor.rose)
          .single;

      expect(saved('new').contactId, 'new');
      expect(saved(null).contactId, isNull);
      expect(
        draft
            .copyWith(
              people: const [DraftPerson(id: 'p1', name: 'Mum', contactId: 'c')],
            )
            .toPeople({}, newColor: CardColor.rose)
            .single
            .contactId,
        'c',
      );
    });

    test('an existing person keeps notes', () {
      final people = draft.toPeople({
        'p1': const Person(
          id: 'p1',
          name: 'Mother',
          color: CardColor.peach,
          notes: 'Tulips',
          photoPath: 'photos/p1.jpg',
        ),
      }, newColor: CardColor.rose);

      expect(people.single.name, 'Mum');
      expect(people.single.color, CardColor.sage);
      expect(people.single.notes, 'Tulips');
    });

    test('a second person keeps their colour, or a new one gets newColor', () {
      final couple = draft.copyWith(
        kind: OccasionKind.anniversary,
        people: const [
          DraftPerson(id: 'p1', name: 'Sam'),
          DraftPerson(id: 'p2', name: 'Leah'),
        ],
      );

      expect(
        couple.toPeople({}, newColor: CardColor.rose).last.color,
        CardColor.rose,
      );
      expect(
        couple
            .toPeople({
              'p2': const Person(id: 'p2', name: 'Leah', color: CardColor.mint),
            }, newColor: CardColor.rose)
            .last
            .color,
        CardColor.mint,
      );
    });
  });
}
