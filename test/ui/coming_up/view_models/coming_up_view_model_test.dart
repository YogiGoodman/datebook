import 'dart:async';

import 'package:datebook/config/dependencies.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/coming_up/view_models/coming_up_view_model.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_library.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeLibrary library;
  late StreamController<LocalDate> today;
  late ProviderContainer container;

  void addCard(
    String id,
    List<String> personIds, {
    required int month,
    required int day,
    OccasionKind kind = OccasionKind.birthday,
  }) {
    library.occasions[id] = anOccasion(
      id: id,
      kind: kind,
      month: month,
      day: day,
    );
    library.occasionPeople[id] = personIds;
  }

  void addPerson(String id, {CardColor color = CardColor.peach}) =>
      library.people[id] = aPerson(id: id, name: id, color: color);

  Future<ComingUpState> load() async {
    container = ProviderContainer(
      overrides: [
        ...fakeAppOverrides(library: library),
        todayProvider.overrideWith((ref) => today.stream),
      ],
    );
    container.listen(comingUpViewModelProvider, (_, _) {});
    final ready = container.read(comingUpViewModelProvider.future);
    today.add(const LocalDate(2027, 1, 1));
    return ready;
  }

  ComingUpState current() => container.read(comingUpViewModelProvider).value!;

  setUp(() {
    library = FakeLibrary();
    today = StreamController<LocalDate>();
  });

  tearDown(() {
    container.dispose();
    unawaited(today.close());
  });

  test('S1.1 cards come soonest first', () async {
    addPerson('Mum');
    addPerson('Sam');
    addCard('mum', ['Mum'], month: 1, day: 10);
    addCard('sam', ['Sam'], month: 1, day: 3);

    final state = await load();

    expect(state.cards.map((card) => card.occasionId), ['sam', 'mum']);
    expect(state.cards.first.daysAway, 2);
  });

  test(
    'S1.4 a shared card names both people and takes the first colour',
    () async {
      addPerson('Sam', color: CardColor.sky);
      addPerson('Leah', color: CardColor.rose);
      addCard(
        'wedding',
        ['Sam', 'Leah'],
        month: 6,
        day: 1,
        kind: OccasionKind.anniversary,
      );

      final card = (await load()).cards.single;

      expect(card.names, ['Sam', 'Leah']);
      expect(card.color, CardColor.sky);
      expect(card.kind, OccasionKind.anniversary);
    },
  );

  test('S1.3 a new day reorders the cards', () async {
    addPerson('Mum');
    addPerson('Sam');
    addCard('mum', ['Mum'], month: 1, day: 10);
    addCard('sam', ['Sam'], month: 1, day: 3);
    await load();

    today.add(const LocalDate(2027, 1, 5));
    await container.read(comingUpViewModelProvider.future);
    await pumpEventQueue();

    expect(current().cards.map((card) => card.occasionId), ['mum', 'sam']);
  });

  test('a saved card appears without reloading', () async {
    addPerson('Mum');
    addCard('mum', ['Mum'], month: 1, day: 10);
    await load();

    addCard('new', ['Mum'], month: 1, day: 2);
    library.changed();
    await pumpEventQueue();

    expect(current().cards.map((card) => card.occasionId), ['new', 'mum']);
  });

  group('FR-006 circle marks', () {
    setUp(() {
      addPerson('Mum');
      addPerson('Dad');
      addCard('mum', ['Mum'], month: 1, day: 10);
      library.circles['work'] = aCircle(id: 'work', name: 'Work', position: 1);
      library.circles['family'] = aCircle(
        id: 'family',
        name: 'Family',
        color: CardColor.lilac,
      );
    });

    test('a card with no circle has no marks', () async {
      expect((await load()).cards.single.circles, isEmpty);
    });

    test('circles are in circle order', () async {
      library.circleMembers['work'] = ['Mum'];
      library.circleMembers['family'] = ['Mum'];

      expect((await load()).cards.single.circles, const [
        CircleMark(id: 'family', name: 'Family', color: CardColor.lilac),
        CircleMark(id: 'work', name: 'Work', color: CardColor.sage),
      ]);
    });

    test('a shared card shows each circle once', () async {
      addCard('wedding', ['Mum', 'Dad'], month: 6, day: 1);
      library.circleMembers['family'] = ['Mum', 'Dad'];

      final wedding = (await load()).cards.last;

      expect(wedding.circles.map((mark) => mark.name), ['Family']);
    });
  });

  group('FR-007 first-run hint', () {
    test('is pending until seen', () async {
      expect((await load()).hintPending, isTrue);
    });

    test('is stored once seen', () async {
      await load();

      await container.read(comingUpViewModelProvider.notifier).markHintSeen();

      expect(current().hintPending, isFalse);
      expect(
        await container
            .read(settingsRepositoryProvider)
            .readFlag(SettingsFlag.pagingSeen),
        isTrue,
      );
    });
  });

  group('D131 balloons rise once a day', () {
    setUp(() => addPerson('Mum'));

    test('are pending when the front card is a birthday today', () async {
      addCard('mum', ['Mum'], month: 1, day: 1);

      expect((await load()).balloonsPending, isTrue);
    });

    test('are pending for an anniversary today', () async {
      addCard(
        'wedding',
        ['Mum'],
        month: 1,
        day: 1,
        kind: OccasionKind.anniversary,
      );

      expect((await load()).balloonsPending, isTrue);
    });

    test('are not pending for "In memory" or another day', () async {
      addCard(
        'grandad',
        ['Mum'],
        month: 1,
        day: 1,
        kind: OccasionKind.memorial,
      );
      addCard('mum', ['Mum'], month: 1, day: 3);

      expect((await load()).balloonsPending, isFalse);
    });

    test('are stored once risen and not pending again that day', () async {
      addCard('mum', ['Mum'], month: 1, day: 1);
      await load();

      await container
          .read(comingUpViewModelProvider.notifier)
          .markBalloonsRisen();

      expect(current().balloonsPending, isFalse);
      expect(
        await container.read(settingsRepositoryProvider).readCelebratedOn(),
        const LocalDate(2027, 1, 1),
      );
    });

    test('are pending again on the next birthday', () async {
      library.settings['celebration.lastDay'] = '2026-12-31';
      addCard('mum', ['Mum'], month: 1, day: 1);

      expect((await load()).balloonsPending, isTrue);
    });

    test('are not pending when already risen today', () async {
      library.settings['celebration.lastDay'] = '2027-01-01';
      addCard('mum', ['Mum'], month: 1, day: 1);

      expect((await load()).balloonsPending, isFalse);
    });
  });

  group('story 5 opening page', () {
    late ComingUpState state;

    setUp(() async {
      addPerson('Ana');
      addPerson('Ben');
      addPerson('Cat');
      addCard('ana', ['Ana'], month: 1, day: 10);
      addCard('ben', ['Ben'], month: 3, day: 5);
      addCard('cat', ['Cat'], month: 3, day: 20);
      state = await load();
    });

    test('S5.1 a month opens on its first card', () {
      expect(state.pageFor(const FocusMonth(2027, 3)), 1);
    });

    test('S5.2 a card opens on that card', () {
      expect(state.pageFor(const FocusCard('cat')), 2);
    });

    test('S5.3 a month with no cards opens on the next card after it', () {
      expect(state.pageFor(const FocusMonth(2027, 2)), 1);
    });

    test('S5.3 a month after every card opens on the first', () {
      expect(state.pageFor(const FocusMonth(2027, 11)), 0);
    });

    test('S5.3 a deleted card opens on the first', () {
      expect(state.pageFor(const FocusCard('gone')), 0);
    });

    test('no focus opens on the first', () {
      expect(state.pageFor(null), 0);
    });
  });
}
