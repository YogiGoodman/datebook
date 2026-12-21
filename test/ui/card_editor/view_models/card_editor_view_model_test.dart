import 'package:datebook/config/dependencies.dart';
import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/animal_face.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/card_editor/view_models/card_editor_view_model.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fake_photo_repository.dart';
import '../../../../testing/fakes/fixed_clock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeLibrary library;
  late FakePhotoRepository photos;
  late ProviderContainer container;

  const newCard = (occasionId: null, circleId: null, name: null);

  ProviderContainer makeContainer() => ProviderContainer(
    overrides: [
      ...fakeAppOverrides(
        library: library,
        photos: photos,
        clock: FixedClock(DateTime(2027, 1, 1, 12)),
      ),
      todayProvider.overrideWith(
        (ref) => Stream.value(const LocalDate(2027, 1, 1)),
      ),
    ],
  );

  Future<CardEditorViewModel> open(EditorTarget target) async {
    container = makeContainer();
    addTearDown(container.dispose);
    final provider = cardEditorViewModelProvider(target);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    return container.read(provider.notifier);
  }

  CardEditorState stateOf(EditorTarget target) =>
      container.read(cardEditorViewModelProvider(target)).requireValue;

  setUp(() {
    photos = FakePhotoRepository();
    library = FakeLibrary()
      ..people['mum'] = aPerson(
        id: 'mum',
        name: 'Mum',
      ).copyWith(notes: 'Likes tulips')
      ..occasions['mum-birthday'] = anOccasion(id: 'mum-birthday')
      ..occasionPeople['mum-birthday'] = ['mum'];
  });

  test('S1.3 a new card is a birthday, no year, no circle, least used '
      'colour, with the day-before nudge on (A34)', () async {
    await open(newCard);
    final state = stateOf(newCard);

    expect(state.isNew, isTrue);
    expect(state.draft.kind, OccasionKind.birthday);
    expect(state.draft.year, isNull);
    expect(state.draft.circleIds, isEmpty);
    expect(state.draft.remindDayBefore, isTrue);
    // Mum is peach, so the next free colour is coral (FR-003).
    expect(state.draft.color, CardColor.coral);
    expect(state.hasChanges, isFalse);
  });

  test('FR-001 a circle id pre-fills the circle', () async {
    const target = (occasionId: null, circleId: 'family', name: null);
    await open(target);

    expect(stateOf(target).draft.circleIds, {'family'});
  });

  test('editing starts from the saved card', () async {
    const target = (occasionId: 'mum-birthday', circleId: null, name: null);
    await open(target);
    final draft = stateOf(target).draft;

    expect(stateOf(target).isNew, isFalse);
    expect(draft.people.single.name, 'Mum');
    expect((draft.month, draft.day, draft.year), (12, 10, 1966));
    expect(draft.color, CardColor.peach);
  });

  test('a missing card is an error', () async {
    const target = (occasionId: 'gone', circleId: null, name: null);
    container = makeContainer();
    addTearDown(container.dispose);
    final provider = cardEditorViewModelProvider(target);
    container.listen(provider, (_, _) {});

    await expectLater(container.read(provider.future), throwsStateError);
  });

  test('FR-002 Save writes person, date and circle in one saveCard', () async {
    library.circles['family'] = aCircle(id: 'family');
    const target = (occasionId: null, circleId: 'family', name: null);
    final viewModel = await open(target);
    viewModel.edit(
      (draft) => draft.copyWith(
        people: [draft.people.single.copyWith(name: ' Sam ')],
        month: 2,
        day: 1,
      ),
    );
    expect(stateOf(target).hasChanges, isTrue);

    expect(await viewModel.save(), isA<Ok<void>>());

    final occasionId = stateOf(target).draft.occasionId;
    final personId = library.occasionPeople[occasionId]!.single;
    expect(library.people[personId]!.name, 'Sam');
    expect(library.occasions[occasionId]!.month, 2);
    expect(library.circleMembers['family'], [personId]);
  });

  test('S3.1 an edit keeps the person\'s notes', () async {
    const target = (occasionId: 'mum-birthday', circleId: null, name: null);
    final viewModel = await open(target);
    viewModel.edit((draft) => draft.copyWith(month: 3, day: 4));

    await viewModel.save();

    expect(library.occasions['mum-birthday']!.month, 3);
    expect(library.people['mum']!.notes, 'Likes tulips');
  });

  test('29 February in a non-leap year is refused', () async {
    final viewModel = await open(newCard);
    viewModel.edit(
      (draft) => draft.copyWith(
        people: [draft.people.single.copyWith(name: 'Leap')],
        month: 2,
        day: 29,
        year: 2001,
      ),
    );

    final result = await viewModel.save();

    expect(
      result,
      isA<Err<void>>().having(
        (err) => err.error,
        'error',
        isA<InvalidOccasion>().having(
          (error) => error.reason,
          'reason',
          InvalidDateReason.notALeapYear,
        ),
      ),
    );
    expect(library.occasions, hasLength(1));
  });

  test('S3.2 delete removes the date and keeps nobody else\'s', () async {
    const target = (occasionId: 'mum-birthday', circleId: null, name: null);
    final viewModel = await open(target);

    expect(await viewModel.delete(), isTrue);
    expect(library.occasions, isEmpty);
  });

  test('the draft does not reset when the cards change', () async {
    final viewModel = await open(newCard);
    viewModel.edit((draft) => draft.copyWith(month: 5, day: 6));
    container.invalidate(cardsProvider);
    library.changed();
    await pumpEventQueue();

    expect(stateOf(newCard).draft.month, 5);
  });

  group('occasion and people', () {
    setUp(() {
      library
        ..people['leah'] = aPerson(id: 'leah', name: 'Leah')
        ..occasions['leah-birthday'] = anOccasion(id: 'leah-birthday')
        ..occasionPeople['leah-birthday'] = ['leah'];
    });

    test('Anniversary adds a second person; Birthday drops them', () async {
      final viewModel = await open(newCard);

      viewModel.chooseKind(OccasionKind.anniversary);
      expect(stateOf(newCard).draft.people, hasLength(2));

      viewModel.chooseKind(OccasionKind.birthday);
      expect(stateOf(newCard).draft.people, hasLength(1));
    });

    test('S2.3 In memory turns the nudge off', () async {
      final viewModel = await open(newCard);
      viewModel
        ..edit((draft) => draft.copyWith(remindDayBefore: true))
        ..chooseKind(OccasionKind.memorial);

      expect(stateOf(newCard).draft.remindDayBefore, isFalse);
    });

    test('typing renames a second person already on the card', () async {
      library.occasionPeople['mum-birthday'] = ['mum', 'leah'];
      library.occasions['mum-birthday'] = anOccasion(
        id: 'mum-birthday',
        kind: OccasionKind.anniversary,
      );
      const target = (occasionId: 'mum-birthday', circleId: null, name: null);
      final viewModel = await open(target);

      viewModel.nameSecond('Leah Brown');

      expect(stateOf(target).draft.people[1].id, 'leah');
      expect(stateOf(target).draft.people[1].name, 'Leah Brown');
    });
  });

  group('photos (story 5.1)', () {
    const target = (occasionId: 'mum-birthday', circleId: null, name: null);

    test(
      'a chosen photo is 3x the sphere and goes on the first person',
      () async {
        final viewModel = await open(target);
        photos.next = 'new.jpg';

        expect(await viewModel.choosePhoto(), isTrue);

        expect(photos.maxSize, 588);
        expect(stateOf(target).draft.people.first.photoPath, 'new.jpg');
      },
    );

    test('a cancel changes nothing', () async {
      final viewModel = await open(target);

      expect(await viewModel.choosePhoto(), isTrue);
      expect(stateOf(target).hasChanges, isFalse);
    });

    test(
      'Save keeps the last pick and removes the others and the old',
      () async {
        library.people['mum'] = library.people['mum']!.copyWith(
          photoPath: 'old.jpg',
        );
        final viewModel = await open(target);
        photos.next = 'first.jpg';
        await viewModel.choosePhoto();
        photos.next = 'second.jpg';
        await viewModel.choosePhoto();

        await viewModel.save();

        expect(library.people['mum']!.photoPath, 'second.jpg');
        expect(photos.deleted, ['first.jpg', 'old.jpg']);
      },
    );

    test('leaving without saving removes what was picked', () async {
      final viewModel = await open(target);
      photos.next = 'new.jpg';
      await viewModel.choosePhoto();

      await viewModel.discard();

      expect(photos.deleted, ['new.jpg']);
    });
  });

  group('animal faces (spec 020)', () {
    const target = (occasionId: 'mum-birthday', circleId: null, name: null);

    test(
      'FR-003 a chosen face is stored as the first person\'s photo',
      () async {
        final viewModel = await open(target);

        expect(await viewModel.chooseAnimal(AnimalFace.owl), isTrue);

        expect(photos.faces, [AnimalFace.owl]);
        expect(stateOf(target).draft.people.first.photoPath, 'owl-1.jpg');
      },
    );

    test('S20.1.5 Save keeps the last choice and removes the others', () async {
      final viewModel = await open(target);
      await viewModel.chooseAnimal(AnimalFace.owl);
      photos.next = 'photo.jpg';
      await viewModel.choosePhoto();
      await viewModel.chooseAnimal(AnimalFace.cat);

      await viewModel.save();

      expect(library.people['mum']!.photoPath, 'cat-2.jpg');
      expect(photos.deleted, ['owl-1.jpg', 'photo.jpg']);
    });

    test('S20.1.5 leaving without saving removes the face', () async {
      final viewModel = await open(target);
      await viewModel.chooseAnimal(AnimalFace.owl);

      await viewModel.discard();

      expect(photos.deleted, ['owl-1.jpg']);
    });

    test('a face that fails changes nothing', () async {
      photos.faceError = StateError('no space');
      final viewModel = await open(target);

      expect(await viewModel.chooseAnimal(AnimalFace.owl), isFalse);
      expect(stateOf(target).hasChanges, isFalse);
    });
  });

  group('an anniversary photo (spec 018)', () {
    const target = (occasionId: 'wedding', circleId: null, name: null);

    setUp(() {
      library
        ..people['mum'] = library.people['mum']!.copyWith(photoPath: 'mum.jpg')
        ..people['dad'] = aPerson(id: 'dad', name: 'Dad')
        ..occasions['wedding'] = anOccasion(
          id: 'wedding',
          kind: OccasionKind.anniversary,
        )
        ..occasionPeople['wedding'] = ['mum', 'dad'];
    });

    test("S1.1 a chosen photo goes on the occasion, not Mum's", () async {
      final viewModel = await open(target);
      photos.next = 'us.jpg';
      await viewModel.choosePhoto();
      await viewModel.save();

      expect(library.occasions['wedding']!.photoPath, 'us.jpg');
      expect(library.people['mum']!.photoPath, 'mum.jpg');
      expect(photos.deleted, isEmpty);
    });

    test('S1.3 removing it deletes its file on save', () async {
      library.occasions['wedding'] = library.occasions['wedding']!.copyWith(
        photoPath: 'us.jpg',
      );
      final viewModel = await open(target);
      expect(stateOf(target).draft.photoPath, 'us.jpg');

      viewModel.removePhoto();
      await viewModel.save();

      expect(library.occasions['wedding']!.photoPath, isNull);
      expect(library.people['mum']!.photoPath, 'mum.jpg');
      expect(photos.deleted, ['us.jpg']);
    });

    test('leaving anniversary removes its photo on save', () async {
      library.occasions['wedding'] = library.occasions['wedding']!.copyWith(
        photoPath: 'us.jpg',
      );
      final viewModel = await open(target);
      viewModel
        ..chooseKind(OccasionKind.birthday)
        ..chooseKind(OccasionKind.anniversary);
      expect(stateOf(target).draft.photoPath, 'us.jpg');

      viewModel.chooseKind(OccasionKind.birthday);
      await viewModel.save();

      expect(library.occasions['wedding']!.photoPath, isNull);
      expect(library.people['mum']!.photoPath, 'mum.jpg');
      expect(photos.deleted, ['us.jpg']);
    });

    test('deleting the card deletes its photo', () async {
      library.occasions['wedding'] = library.occasions['wedding']!.copyWith(
        photoPath: 'us.jpg',
      );
      final viewModel = await open(target);

      expect(await viewModel.delete(), isTrue);
      expect(photos.deleted, ['us.jpg']);
    });
  });
}
