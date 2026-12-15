import 'dart:async';

import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/card_detail/view_models/card_detail_view_model.dart';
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

  void addPerson(String id, {String? notes}) =>
      library.people[id] = aPerson(id: id, name: id).copyWith(notes: notes);

  void addCard(
    String id,
    List<String> personIds, {
    required int month,
    required int day,
    OccasionKind kind = OccasionKind.birthday,
    String? label,
  }) {
    library.occasions[id] = anOccasion(
      id: id,
      kind: kind,
      month: month,
      day: day,
      label: label,
    );
    library.occasionPeople[id] = personIds;
  }

  Future<CardDetailState?> load(String occasionId) async {
    today = StreamController<LocalDate>();
    container = ProviderContainer(
      overrides: [
        ...fakeAppOverrides(library: library),
        todayProvider.overrideWith((ref) => today.stream),
      ],
    );
    final provider = cardDetailViewModelProvider(occasionId);
    container.listen(provider, (_, _) {});
    final ready = container.read(provider.future);
    today.add(const LocalDate(2027, 1, 1));
    return ready;
  }

  setUp(() {
    library = FakeLibrary();
  });

  tearDown(() {
    container.dispose();
    unawaited(today.close());
  });

  test('S1.3 both of a person\'s dates, the opened one first', () async {
    addPerson('Mum');
    addCard('birthday', ['Mum'], month: 3, day: 1);
    addCard(
      'name-day',
      ['Mum'],
      month: 2,
      day: 1,
      kind: OccasionKind.other,
      label: 'Name day',
    );

    final fromBirthday = await load('birthday');
    expect(fromBirthday!.card.occasionId, 'birthday');
    expect(fromBirthday.dates.map((card) => card.occasionId), [
      'birthday',
      'name-day',
    ]);
    container.dispose();
    unawaited(today.close());

    final fromNameDay = await load('name-day');
    expect(fromNameDay!.dates.map((card) => card.occasionId), [
      'name-day',
      'birthday',
    ]);
  });

  test('other dates follow in date order', () async {
    addPerson('Mum');
    addCard('opened', ['Mum'], month: 6, day: 1);
    addCard('later', ['Mum'], month: 9, day: 1, kind: OccasionKind.other);
    addCard('sooner', ['Mum'], month: 2, day: 1, kind: OccasionKind.other);

    final state = await load('opened');

    expect(state!.dates.map((card) => card.occasionId), [
      'opened',
      'sooner',
      'later',
    ]);
  });

  test('a couple\'s dates are listed once each', () async {
    addPerson('Sam');
    addPerson('Leah');
    addCard(
      'wedding',
      ['Sam', 'Leah'],
      month: 6,
      day: 1,
      kind: OccasionKind.anniversary,
    );
    addCard('sam', ['Sam'], month: 2, day: 1);
    addCard('leah', ['Leah'], month: 3, day: 1);
    addPerson('Other');
    addCard('other', ['Other'], month: 1, day: 5);

    final state = await load('wedding');

    expect(state!.dates.map((card) => card.occasionId), [
      'wedding',
      'sam',
      'leah',
    ]);
  });

  test('notes come only from people who have them', () async {
    addPerson('Sam', notes: 'Likes jazz');
    addPerson('Leah', notes: '  ');
    addCard('wedding', ['Sam', 'Leah'], month: 6, day: 1);

    final state = await load('wedding');

    expect(state!.notes, [const PersonNotes(name: 'Sam', notes: 'Likes jazz')]);
  });

  test('an unknown occasion is null', () async {
    addPerson('Mum');
    addCard('mum', ['Mum'], month: 6, day: 1);

    expect(await load('gone'), isNull);
  });

  test('a deleted occasion turns the state null', () async {
    addPerson('Mum');
    addCard('mum', ['Mum'], month: 6, day: 1);
    await load('mum');

    await container.read(cardRepositoryProvider).deleteOccasion('mum');
    await pumpEventQueue();

    expect(container.read(cardDetailViewModelProvider('mum')).value, isNull);
  });
}
