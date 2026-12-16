import 'package:datebook/domain/search/name_index.dart';
import 'package:datebook/ui/coming_up/view_models/coming_up_view_model.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Coming up's cards by name, rebuilt only when the cards change (FR-001).
final nameIndexProvider = Provider.autoDispose<NameIndex<CardView>>((ref) {
  final cards = ref.watch(comingUpViewModelProvider).value?.cards ?? const [];
  return NameIndex(cards, (card) => card.names);
});

final searchViewModelProvider =
    NotifierProvider.autoDispose<SearchViewModel, String>(SearchViewModel.new);

/// The query typed so far.
class SearchViewModel extends Notifier<String> {
  @override
  String build() => '';

  void type(String query) => state = query;
}

/// The cards whose names hold the query, soonest first; none before typing.
final searchResultsProvider = Provider.autoDispose<List<CardView>>(
  (ref) =>
      ref.watch(nameIndexProvider).search(ref.watch(searchViewModelProvider)),
);
