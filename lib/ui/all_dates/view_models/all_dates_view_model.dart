import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/ui/coming_up/view_models/coming_up_view_model.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One month of All dates: its first day and its cards, soonest first.
typedef MonthSection = ({LocalDate month, List<CardView> cards});

/// [cards], already soonest first, split by calendar month; months with no
/// cards are left out (spec 016 story 1.2).
List<MonthSection> groupByMonth(List<CardView> cards) {
  final sections = <MonthSection>[];
  for (final card in cards) {
    final month = LocalDate(card.on.year, card.on.month, 1);
    if (sections.isEmpty || sections.last.month != month) {
      sections.add((month: month, cards: [card]));
    } else {
      sections.last.cards.add(card);
    }
  }
  return sections;
}

/// Coming up's cards by month; null until they load.
final allDatesViewModelProvider = Provider.autoDispose<List<MonthSection>?>((
  ref,
) {
  final cards = ref.watch(comingUpViewModelProvider).value?.cards;
  return cards == null ? null : groupByMonth(cards);
});
