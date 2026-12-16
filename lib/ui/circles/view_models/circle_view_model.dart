import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/ui/circles/view_models/circles_view_model.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/circle_view.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'circle_view_model.freezed.dart';

@freezed
abstract class CircleState with _$CircleState {
  const factory CircleState({
    required CircleView circle,

    /// One card per person, their next date, soonest first; a card two
    /// members share shows once.
    required List<CardView> cards,
  }) = _CircleState;
}

/// Null once the circle is gone.
final circleViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CircleViewModel, CircleState?, String>(CircleViewModel.new);

class CircleViewModel extends AsyncNotifier<CircleState?> {
  CircleViewModel(this.circleId);

  final String circleId;

  @override
  Future<CircleState?> build() async {
    final circles = await ref.watch(circlesViewModelProvider.future);
    final circle = circles.where((c) => c.id == circleId).firstOrNull;
    if (circle == null) return null;
    final today = await ref.watch(todayProvider.future);
    final cards = await ref.watch(cardsProvider.future);
    final byPerson = await ref.watch(circlesByPersonProvider.future);
    final photos = await ref.watch(photosDirectoryProvider.future);
    bool member(String personId) =>
        byPerson[personId]?.any((c) => c.id == circleId) ?? false;

    final placed = <String>{};
    final shown = <String>{};
    final views = <CardView>[];
    for (final entry in upcoming(cards, today)) {
      final members = [
        for (final person in entry.card.people)
          if (member(person.id)) person.id,
      ];
      if (members.isEmpty || members.every(placed.contains)) continue;
      if (!shown.add(entry.card.occasion.id)) continue;
      placed.addAll(members);
      views.add(CardView.from(entry, byPerson, photosDirectory: photos));
    }
    return CircleState(circle: circle, cards: views);
  }

  /// False when the delete failed; the pile follows the cards on success.
  Future<bool> delete(String occasionId) async =>
      (await ref.read(cardRepositoryProvider).deleteOccasion(occasionId)) is Ok;
}
