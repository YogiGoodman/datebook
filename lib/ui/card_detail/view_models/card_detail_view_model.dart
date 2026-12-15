import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'card_detail_view_model.freezed.dart';

@freezed
abstract class PersonNotes with _$PersonNotes {
  const factory PersonNotes({required String name, required String notes}) =
      _PersonNotes;
}

@freezed
abstract class CardDetailState with _$CardDetailState {
  const factory CardDetailState({
    required CardView card,

    /// The opened card first, then the people's other dates in date order.
    required List<CardView> dates,

    /// Only people with notes.
    required List<PersonNotes> notes,
  }) = _CardDetailState;
}

/// Null when the occasion no longer exists.
final cardDetailViewModelProvider =
    AsyncNotifierProvider.family<CardDetailViewModel, CardDetailState?, String>(
      CardDetailViewModel.new,
    );

class CardDetailViewModel extends AsyncNotifier<CardDetailState?> {
  CardDetailViewModel(this.occasionId);

  final String occasionId;

  @override
  Future<CardDetailState?> build() async {
    final today = await ref.watch(todayProvider.future);
    final cards = await ref.watch(cardsProvider.future);
    final circles = await ref.watch(circlesByPersonProvider.future);
    final photos = await ref.watch(photosDirectoryProvider.future);
    final entries = upcoming(cards, today);
    final opened = entries
        .where((entry) => entry.card.occasion.id == occasionId)
        .firstOrNull;
    if (opened == null) return null;
    final people = opened.card.people;
    final ids = {for (final person in people) person.id};
    final others = entries.where(
      (entry) =>
          entry != opened &&
          entry.card.people.any((person) => ids.contains(person.id)),
    );
    return CardDetailState(
      card: CardView.from(opened, circles, photosDirectory: photos),
      dates: [
        for (final entry in [opened, ...others])
          CardView.from(entry, circles, photosDirectory: photos),
      ],
      notes: [
        for (final person in people)
          if (person.notes?.trim() case final notes? when notes.isNotEmpty)
            PersonNotes(name: person.name, notes: notes),
      ],
    );
  }

  /// False when the delete failed; the state turns null on success.
  Future<bool> delete() async =>
      (await ref.read(cardRepositoryProvider).deleteOccasion(occasionId)) is Ok;
}
