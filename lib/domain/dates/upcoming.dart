import 'package:datebook/domain/dates/date_rules.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';

/// A card's next occurrence as seen from one day.
final class Upcoming {
  const Upcoming({
    required this.card,
    required this.on,
    required this.daysAway,
    this.count,
  });

  final OccasionCard card;
  final LocalDate on;

  /// 0 is today.
  final int daysAway;

  /// Null for "In memory" days and unknown years.
  final int? count;
}

/// One entry per card, ordered by date, then names, then occasion id, so the
/// order never changes between rebuilds (FR-004).
List<Upcoming> upcoming(List<OccasionCard> cards, LocalDate today) {
  final entries = [for (final card in cards) _upcoming(card, today)];
  entries.sort((a, b) {
    final byDate = a.on.compareTo(b.on);
    if (byDate != 0) return byDate;
    final byNames = _sortKey(a.card).compareTo(_sortKey(b.card));
    if (byNames != 0) return byNames;
    return a.card.occasion.id.compareTo(b.card.occasion.id);
  });
  return entries;
}

Upcoming _upcoming(OccasionCard card, LocalDate today) {
  final occasion = card.occasion;
  final on = nextOccurrence(occasion.month, occasion.day, today);
  return Upcoming(
    card: card,
    on: on,
    daysAway: today.daysUntil(on),
    count: countAt(
      sinceYear: occasion.year,
      occurrence: on,
      isMemorial: occasion.kind == OccasionKind.memorial,
    ),
  );
}

String _sortKey(OccasionCard card) =>
    card.people.map((person) => person.name.toLowerCase()).join('\u0000');
