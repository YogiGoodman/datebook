import 'package:datebook/config/dependencies.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'coming_up_view_model.freezed.dart';

@freezed
abstract class ComingUpState with _$ComingUpState {
  const factory ComingUpState({
    required List<CardView> cards,
    required LocalDate today,
    required bool hintPending,
  }) = _ComingUpState;

  const ComingUpState._();

  /// The card, else the first card on or after the month, else the first
  /// (story 5).
  int pageFor(ComingUpFocus? focus) {
    final index = switch (focus) {
      null => 0,
      FocusCard(:final occasionId) => cards.indexWhere(
        (card) => card.occasionId == occasionId,
      ),
      FocusMonth(:final year, :final month) => cards.indexWhere(
        (card) => !card.on.isBefore(LocalDate(year, month, 1)),
      ),
    };
    return index < 0 ? 0 : index;
  }
}

final _cardsProvider = StreamProvider<List<OccasionCard>>(
  (ref) => ref.watch(cardRepositoryProvider).watchCards(),
);

final _circlesByPersonProvider = StreamProvider<Map<String, List<Circle>>>(
  (ref) => ref.watch(circleRepositoryProvider).watchCirclesByPerson(),
);

final comingUpViewModelProvider =
    AsyncNotifierProvider<ComingUpViewModel, ComingUpState>(
      ComingUpViewModel.new,
    );

class ComingUpViewModel extends AsyncNotifier<ComingUpState> {
  @override
  Future<ComingUpState> build() async {
    final today = await ref.watch(todayProvider.future);
    final cards = await ref.watch(_cardsProvider.future);
    final circles = await ref.watch(_circlesByPersonProvider.future);
    final seen = await ref
        .read(settingsRepositoryProvider)
        .readFlag(SettingsFlag.pagingSeen);
    return ComingUpState(
      cards: [
        for (final entry in upcoming(cards, today))
          CardView.from(entry, circles),
      ],
      today: today,
      hintPending: !seen,
    );
  }

  /// Once the first-run nudge has played (FR-007).
  Future<void> markHintSeen() async {
    await ref
        .read(settingsRepositoryProvider)
        .writeFlag(SettingsFlag.pagingSeen, value: true);
    if (state.value case final current?) {
      state = AsyncData(current.copyWith(hintPending: false));
    }
  }
}
