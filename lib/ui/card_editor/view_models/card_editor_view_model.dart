import 'package:datebook/config/dependencies.dart';
import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/card_draft.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/ids.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'card_editor_view_model.freezed.dart';

/// What the editor opened on: a card's id, or null for a new card, which
/// may start in a circle (FR-001).
/// [name] starts a new card's first name, as search's Add a card does.
typedef EditorTarget = ({String? occasionId, String? circleId, String? name});

@freezed
abstract class CardEditorState with _$CardEditorState {
  const factory CardEditorState({
    required CardDraft draft,
    required CardDraft original,
    required LocalDate today,

    /// Everyone on a card, by id.
    required Map<String, Person> people,
    required List<Circle> circles,

    /// The circles each person is in, for the card's header (D61).
    required Map<String, List<Circle>> circlesByPerson,

    /// Where photos are, to show the draft's.
    required String photosDirectory,
    required bool isNew,
  }) = _CardEditorState;

  const CardEditorState._();

  bool get hasChanges => draft != original;

  /// The draft's circles in their order, as the card marks them.
  List<Circle> get cardCircles => {
    for (final list in draftCircles.values)
      for (final circle in list) circle.id: circle,
  }.values.toList()..sort((a, b) => a.position.compareTo(b.position));

  /// The circles the card will show: its people's, with the draft's ticks
  /// and unticks applied.
  Map<String, List<Circle>> get draftCircles {
    final left = original.circleIds.difference(draft.circleIds);
    return {
      for (final person in draft.people)
        person.id: [
          for (final circle in circles)
            if (draft.circleIds.contains(circle.id) ||
                (!left.contains(circle.id) &&
                    (circlesByPerson[person.id] ?? const []).any(
                      (c) => c.id == circle.id,
                    )))
              circle,
        ],
    };
  }

  /// People to offer as an anniversary's second person, by name.
  List<Person> partnersFor(String query) {
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return const [];
    final first = draft.people.first.id;
    return [
      for (final person in people.values)
        if (person.id != first && person.name.toLowerCase().contains(text))
          person,
    ]..sort((a, b) => a.name.compareTo(b.name));
  }
}

final cardEditorViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CardEditorViewModel, CardEditorState, EditorTarget>(
      CardEditorViewModel.new,
    );

class CardEditorViewModel extends AsyncNotifier<CardEditorState> {
  CardEditorViewModel(this.target);

  final EditorTarget target;

  @override
  Future<CardEditorState> build() async {
    // Read once: a draft must not reset when the cards or the day change.
    // The listens keep today and the circles alive while they load.
    ref
      ..listen(todayProvider, (_, _) {})
      ..listen(circlesProvider, (_, _) {})
      ..listen(circlesByPersonProvider, (_, _) {});
    final today = await ref.read(todayProvider.future);
    final cards = await ref.read(cardRepositoryProvider).loadCards();
    final circles = await ref.read(circlesProvider.future);
    final circlesByPerson = await ref.read(circlesByPersonProvider.future);
    final photosDirectory = await ref.read(photoRepositoryProvider).directory();
    final dayBefore = await ref
        .read(settingsRepositoryProvider)
        .readFlag(SettingsFlag.dayBeforeByDefault);
    final people = {
      for (final card in cards)
        for (final person in card.people) person.id: person,
    };
    final editing = target.occasionId == null
        ? null
        : cards
              .where((card) => card.occasion.id == target.occasionId)
              .firstOrNull;
    if (target.occasionId != null && editing == null) {
      throw StateError('No card ${target.occasionId}');
    }
    final draft = editing == null
        ? CardDraft(
            occasionId: newId(),
            people: [_newPerson(target.name?.trim() ?? '')],
            kind: OccasionKind.birthday,
            color: _newColor(people),
            remindDayBefore: dayBefore,
            circleIds: {?target.circleId},
          )
        : CardDraft(
            occasionId: editing.occasion.id,
            people: [
              for (final person in editing.people)
                DraftPerson(
                  id: person.id,
                  name: person.name,
                  photoPath: person.photoPath,
                ),
            ],
            kind: editing.occasion.kind,
            color: editing.people.first.color,
            month: editing.occasion.month,
            day: editing.occasion.day,
            year: editing.occasion.year,
            label: editing.occasion.label,
            remindDayBefore: editing.remindDayBefore,
            circleIds: {
              for (final circle in circles)
                if (editing.people.every(
                  (person) => (circlesByPerson[person.id] ?? const []).any(
                    (c) => c.id == circle.id,
                  ),
                ))
                  circle.id,
            },
          );
    return CardEditorState(
      draft: draft,
      original: draft,
      today: today,
      people: people,
      circles: circles,
      circlesByPerson: circlesByPerson,
      photosDirectory: photosDirectory,
      isNew: editing == null,
    );
  }

  static CardColor _newColor(Map<String, Person> people) =>
      leastUsedColor(people.values.map((person) => person.color));

  void toggleCircle(String circleId) => edit(
    (draft) => draft.copyWith(
      circleIds: draft.circleIds.contains(circleId)
          ? ({...draft.circleIds}..remove(circleId))
          : {...draft.circleIds, circleId},
    ),
  );

  void edit(CardDraft Function(CardDraft draft) change) {
    final current = state.requireValue;
    state = AsyncData(current.copyWith(draft: change(current.draft)));
  }

  void name(String name) => edit(
    (draft) => draft.copyWith(
      people: [
        draft.people.first.copyWith(name: name),
        ...draft.people.skip(1),
      ],
    ),
  );

  /// An anniversary has two people (D70); "In memory" starts without the
  /// day-before nudge (story 2.3).
  void chooseKind(OccasionKind kind) => edit((draft) {
    final first = draft.people.first;
    return draft.copyWith(
      kind: kind,
      people: kind == OccasionKind.anniversary
          ? [first, draft.people.elementAtOrNull(1) ?? _newPerson()]
          : [first],
      remindDayBefore: kind == OccasionKind.memorial
          ? false
          : draft.remindDayBefore,
    );
  });

  /// Typing renames a second person who is new or was already on the card;
  /// typing over someone chosen from the list starts a new person instead.
  void nameSecond(String name) => edit((draft) {
    final second = draft.people[1];
    final keep =
        !state.requireValue.people.containsKey(second.id) ||
        state.requireValue.original.people.any((p) => p.id == second.id);
    return draft.copyWith(
      people: [
        draft.people.first,
        keep ? second.copyWith(name: name) : _newPerson(name),
      ],
    );
  });

  void chooseSecond(Person person) => edit(
    (draft) => draft.copyWith(
      people: [
        draft.people.first,
        DraftPerson(
          id: person.id,
          name: person.name,
          photoPath: person.photoPath,
        ),
      ],
    ),
  );

  /// Photos picked here and not yet saved, removed if the editor is left.
  final _picked = <String>[];

  /// The system picker; the first person's photo, stored at 3x the sphere
  /// (story 5.1). False when it failed.
  Future<bool> choosePhoto() async {
    final result = await ref
        .read(photoRepositoryProvider)
        .choose(maxSize: photoMaxSize);
    if (result case Ok(value: final name?)) {
      _picked.add(name);
      edit(
        (draft) => draft.copyWith(
          people: [
            draft.people.first.copyWith(photoPath: name),
            ...draft.people.skip(1),
          ],
        ),
      );
    }
    return result is Ok;
  }

  /// Takes the photo off the card; its file goes when the card is saved
  /// (story 5.4).
  void removePhoto() => edit(
    (draft) => draft.copyWith(
      people: [
        draft.people.first.copyWith(photoPath: null),
        ...draft.people.skip(1),
      ],
    ),
  );

  /// The sphere's largest size, at 3x.
  static const photoMaxSize = AppSizes.sphere * 3;

  /// Removes photos picked but not kept.
  Future<void> discard() => _removePhotos(keep: null);

  Future<void> _removePhotos({required String? keep}) async {
    final photos = ref.read(photoRepositoryProvider);
    for (final name in _picked) {
      if (name != keep) await photos.delete(name);
    }
    _picked.clear();
  }

  static DraftPerson _newPerson([String name = '']) =>
      DraftPerson(id: newId(), name: name);

  /// One `saveCard`, so people, date and circle are one transaction
  /// (FR-002). An invalid date is an [InvalidOccasion].
  Future<Result<void>> save() async {
    final CardEditorState(:draft, :original, :today, :people, :isNew) =
        state.requireValue;
    // A new card's people are in no circle yet, whatever it started with.
    final before = isNew ? const <String>{} : original.circleIds;
    final check = validateYearlyDate(
      month: draft.month!,
      day: draft.day!,
      year: draft.year,
      today: today,
    );
    if (check.reason case final reason?) return Err(InvalidOccasion(reason));
    final saved = await ref
        .read(cardRepositoryProvider)
        .saveCard(
          draft.toOccasion(),
          draft.toPeople(people, newColor: _newColor(people)),
          joinCircles: draft.circleIds.difference(before),
          leaveCircles: before.difference(draft.circleIds),
        );
    if (saved is Ok) {
      final photo = draft.people.first.photoPath;
      final replaced = state.requireValue.original.people.first.photoPath;
      await _removePhotos(keep: photo);
      if (replaced != null && replaced != photo) {
        await ref.read(photoRepositoryProvider).delete(replaced);
      }
    }
    return saved;
  }

  Future<bool> delete() async =>
      (await ref
              .read(cardRepositoryProvider)
              .deleteOccasion(state.requireValue.draft.occasionId))
          is Ok;
}
