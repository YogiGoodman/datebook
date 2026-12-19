import 'package:datebook/config/dependencies.dart';
import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/contract/device_access.dart';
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

    /// Linked contacts' names by contact id: read from Contacts, or as the
    /// picker gave them; never stored (spec 019 FR-004).
    @Default(<String, String>{}) Map<String, String> contactNames,

    /// The linked contacts Datebook can read now, so their numbers can be
    /// read on the day (spec 019 story 2).
    @Default(<String>{}) Set<String> readableContacts,
  }) = _CardEditorState;

  const CardEditorState._();

  bool get hasChanges => draft != original;

  /// The people whose contact row shows: none on "In memory" (spec 019
  /// FR-001).
  bool get showsContacts => draft.kind != OccasionKind.memorial;

  /// A linked contact whose number can't be read, so Call and Message
  /// won't show until Contacts is on (spec 019 story 2.2 and 2.3).
  bool get contactsBlocked =>
      showsContacts &&
      draft.people.any(
        (person) =>
            person.contactId != null &&
            !readableContacts.contains(person.contactId),
      );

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
                  contactId: person.contactId,
                ),
            ],
            kind: editing.occasion.kind,
            color: editing.people.first.color,
            month: editing.occasion.month,
            day: editing.occasion.day,
            year: editing.occasion.year,
            label: editing.occasion.label,
            photoPath: editing.occasion.photoPath,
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
    // Read without asking: the prompt waits for a pick (FR-005).
    final names = await _contactNames(draft);
    return CardEditorState(
      contactNames: names,
      readableContacts: names.keys.toSet(),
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

  /// Names the card's second person (D129).
  void nameSecond(String name) => edit(
    (draft) => draft.copyWith(
      people: [
        draft.people.first,
        draft.people[1].copyWith(name: name),
      ],
    ),
  );

  /// The system picker for person [index]; asks for Contacts after a pick
  /// when it hasn't been answered (spec 019 story 1.2, story 2, story 4).
  /// True when a contact was picked.
  Future<bool> pickContact(int index) async {
    final contacts = ref.read(contactsServiceProvider);
    final picked = await contacts.pick();
    if (picked == null) return false;
    final current = state.requireValue;
    edit((draft) {
      final person = draft.people[index];
      final named = current.isNew && index == 0 && person.name.trim().isEmpty;
      return draft.copyWith(
        people: [
          for (final (i, p) in draft.people.indexed)
            i == index
                ? person.copyWith(
                    contactId: picked.id,
                    name: named ? picked.name : person.name,
                  )
                : p,
        ],
      );
    });
    if (await contacts.access() == DeviceAccess.notAsked) {
      await contacts.request();
    }
    final readable = await contacts.nameOf(picked.id) != null;
    final after = state.requireValue;
    state = AsyncData(
      after.copyWith(
        contactNames: {...after.contactNames, picked.id: picked.name},
        readableContacts: readable
            ? {...after.readableContacts, picked.id}
            : ({...after.readableContacts}..remove(picked.id)),
      ),
    );
    return true;
  }

  /// Takes the link off person [index]; Contacts is never changed.
  void unlinkContact(int index) => edit(
    (draft) => draft.copyWith(
      people: [
        for (final (i, person) in draft.people.indexed)
          i == index ? person.copyWith(contactId: null) : person,
      ],
    ),
  );

  /// Datebook's page in the system settings, to turn Contacts on.
  Future<void> openContactsSettings() =>
      ref.read(contactsServiceProvider).openSettings();

  Future<Map<String, String>> _contactNames(CardDraft draft) async {
    final contacts = ref.read(contactsServiceProvider);
    return {
      for (final person in draft.people)
        if (person.contactId case final id?)
          if (await contacts.nameOf(id) case final name?) id: name,
    };
  }

  /// Reads the linked contacts again, as when coming back from Settings.
  Future<void> refreshContacts() async {
    final names = await _contactNames(state.requireValue.draft);
    final current = state.requireValue;
    state = AsyncData(
      current.copyWith(
        contactNames: {...current.contactNames, ...names},
        readableContacts: names.keys.toSet(),
      ),
    );
  }

  /// Photos picked here and not yet saved, removed if the editor is left.
  final _picked = <String>[];

  /// The system picker, stored at 3x the sphere (story 5.1): an
  /// anniversary's own photo, otherwise the first person's (spec 018).
  /// False when it failed.
  Future<bool> choosePhoto() async {
    final result = await ref
        .read(photoRepositoryProvider)
        .choose(maxSize: photoMaxSize);
    if (result case Ok(value: final name?)) {
      _picked.add(name);
      edit((draft) => _withPhoto(draft, name));
    }
    return result is Ok;
  }

  /// Takes the photo off the card; its file goes when the card is saved
  /// (story 5.4).
  void removePhoto() => edit((draft) => _withPhoto(draft, null));

  static CardDraft _withPhoto(CardDraft draft, String? name) =>
      draft.kind == OccasionKind.anniversary
      ? draft.copyWith(photoPath: name)
      : draft.copyWith(
          people: [
            draft.people.first.copyWith(photoPath: name),
            ...draft.people.skip(1),
          ],
        );

  /// The sphere's largest size, at 3x.
  static const photoMaxSize = AppSizes.sphere * 3;

  /// Removes photos picked but not kept.
  Future<void> discard() => _removePhotos(keep: const {});

  Future<void> _removePhotos({required Set<String> keep}) async {
    final photos = ref.read(photoRepositoryProvider);
    for (final name in _picked) {
      if (!keep.contains(name)) await photos.delete(name);
    }
    _picked.clear();
  }

  /// The files a draft keeps: the first person's, and an anniversary's own.
  static Set<String> _photosOf(CardDraft draft) => {
    ?draft.people.first.photoPath,
    if (draft.kind == OccasionKind.anniversary) ?draft.photoPath,
  };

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
      final keep = _photosOf(draft);
      await _removePhotos(keep: keep);
      for (final replaced in _photosOf(state.requireValue.original)) {
        if (!keep.contains(replaced)) {
          await ref.read(photoRepositoryProvider).delete(replaced);
        }
      }
    }
    return saved;
  }

  Future<bool> delete() =>
      ref.read(deleteCardProvider)(state.requireValue.draft.occasionId);
}
