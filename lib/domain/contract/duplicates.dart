import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/search/fold.dart';

/// How a preview card meets the cards already kept (spec 012 story 1.2).
enum PreviewMatch { fresh, likelyDuplicate, updates }

/// Finds, for each preview card, whether it updates a card by id (a
/// `.datebook` re-import), or is likely one already kept: the same kind,
/// month and day, and the same names as search folds them.
List<PreviewMatch> matchPreview(
  List<PreviewCard> cards,
  Iterable<OccasionCard> existing,
) {
  String key(String kind, int month, int day, Iterable<String> names) =>
      '$kind $month $day ${[for (final n in names) fold(n.trim())].join('\u0000')}';
  final ids = {for (final card in existing) card.occasion.id};
  final keys = {
    for (final card in existing)
      key(
        card.occasion.kind.name,
        card.occasion.month,
        card.occasion.day,
        card.people.map((p) => p.name),
      ),
  };
  return [
    for (final card in cards)
      if (card.occasionId != null && ids.contains(card.occasionId))
        PreviewMatch.updates
      else if (keys.contains(
        key(
          card.kind.name,
          card.month,
          card.day,
          card.people.map((p) => p.name),
        ),
      ))
        PreviewMatch.likelyDuplicate
      else
        PreviewMatch.fresh,
  ];
}
