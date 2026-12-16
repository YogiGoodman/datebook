import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/ui/circle_view.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final circlesViewModelProvider =
    AsyncNotifierProvider<CirclesViewModel, List<CircleView>>(
      CirclesViewModel.new,
    );

/// The circles in their order, each with its count and first four faces.
class CirclesViewModel extends AsyncNotifier<List<CircleView>> {
  @override
  Future<List<CircleView>> build() async {
    final today = await ref.watch(todayProvider.future);
    final cards = await ref.watch(cardsProvider.future);
    final circles = await ref.watch(circlesProvider.future);
    final byPerson = await ref.watch(circlesByPersonProvider.future);
    final photos = await ref.watch(photosDirectoryProvider.future);

    // Soonest date first, so the faces shown are the next to come.
    final soonest = upcoming(cards, today);
    final people = <String, Person>{
      for (final entry in soonest)
        for (final person in entry.card.people) person.id: person,
      for (final card in cards)
        for (final person in card.people) person.id: person,
    }.values;
    return [
      for (final circle in circles)
        () {
          final members = [
            for (final person in people)
              if (byPerson[person.id]?.any((c) => c.id == circle.id) ?? false)
                person,
          ];
          final ids = {for (final person in members) person.id};
          final next = soonest
              .where((e) => e.card.people.any((p) => ids.contains(p.id)))
              .firstOrNull;
          return CircleView(
            id: circle.id,
            name: circle.name,
            color: circle.color,
            count: members.length,
            faces: [
              for (final person in members.take(4))
                CircleFace(
                  initials: CardWords.initials([person.name]),
                  color: person.color,
                  photo: person.photoPath == null
                      ? null
                      : '$photos/${person.photoPath}',
                ),
            ],
            nextNames: [
              for (final person in next?.card.people ?? const <Person>[])
                person.name,
            ],
            nextDays: next?.daysAway,
            nextKind: next?.card.occasion.kind,
            nextLabel: next?.card.occasion.label,
          );
        }(),
    ];
  }

  /// Keeps the circle's people and their cards (story 3.3).
  Future<Result<void>> delete(String circleId) =>
      ref.read(circleRepositoryProvider).deleteCircle(circleId);
}
