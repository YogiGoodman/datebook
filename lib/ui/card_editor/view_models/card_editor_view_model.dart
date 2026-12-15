import 'package:datebook/config/dependencies.dart';
import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/card_draft.dart';
import 'package:datebook/domain/models/ids.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'card_editor_view_model.freezed.dart';

/// What the editor opened on: a card's id, or null for a new card, which
/// may start in a circle (FR-001).
typedef EditorTarget = ({String? occasionId, String? circleId});

@freezed
abstract class CardEditorState with _$CardEditorState {
  const factory CardEditorState({
    required CardDraft draft,
    required CardDraft original,
    required LocalDate today,

    /// Everyone on a card, by id.
    required Map<String, Person> people,
    required bool isNew,
  }) = _CardEditorState;

  const CardEditorState._();

  bool get hasChanges => draft != original;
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
    // The listen keeps today alive while it loads.
    ref.listen(todayProvider, (_, _) {});
    final today = await ref.read(todayProvider.future);
    final cards = await ref.read(cardRepositoryProvider).loadCards();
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
            people: [DraftPerson(id: newId(), name: '')],
            kind: OccasionKind.birthday,
            color: _newColor(people),
            circleId: target.circleId,
          )
        : CardDraft(
            occasionId: editing.occasion.id,
            people: [
              for (final person in editing.people)
                DraftPerson(id: person.id, name: person.name),
            ],
            kind: editing.occasion.kind,
            color: editing.people.first.color,
            month: editing.occasion.month,
            day: editing.occasion.day,
            year: editing.occasion.year,
            label: editing.occasion.label,
            remindDayBefore: editing.remindDayBefore,
          );
    return CardEditorState(
      draft: draft,
      original: draft,
      today: today,
      people: people,
      isNew: editing == null,
    );
  }

  static CardColor _newColor(Map<String, Person> people) =>
      leastUsedColor(people.values.map((person) => person.color));

  void edit(CardDraft Function(CardDraft draft) change) {
    final current = state.requireValue;
    state = AsyncData(current.copyWith(draft: change(current.draft)));
  }

  /// One `saveCard`, so people, date and circle are one transaction
  /// (FR-002). An invalid date is an [InvalidOccasion].
  Future<Result<void>> save() async {
    final CardEditorState(:draft, :today, :people) = state.requireValue;
    final check = validateYearlyDate(
      month: draft.month!,
      day: draft.day!,
      year: draft.year,
      today: today,
    );
    if (check.reason case final reason?) return Err(InvalidOccasion(reason));
    return ref
        .read(cardRepositoryProvider)
        .saveCard(
          draft.toOccasion(),
          draft.toPeople(people, newColor: _newColor(people)),
          circleId: draft.circleId,
        );
  }

  Future<bool> delete() async =>
      (await ref
              .read(cardRepositoryProvider)
              .deleteOccasion(state.requireValue.draft.occasionId))
          is Ok;
}
