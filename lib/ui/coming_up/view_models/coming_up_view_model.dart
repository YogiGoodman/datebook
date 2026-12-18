import 'package:datebook/config/dependencies.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/occasion.dart';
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

    /// The front card celebrates today and its balloons haven't risen yet
    /// today (D131).
    @Default(false) bool balloonsPending,

    /// Today's cards' numbers from Contacts, by occasion id, for Call and
    /// Message (spec 012 story 4).
    @Default({}) Map<String, List<DayPhone>> phones,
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

final comingUpViewModelProvider =
    AsyncNotifierProvider<ComingUpViewModel, ComingUpState>(
      ComingUpViewModel.new,
    );

class ComingUpViewModel extends AsyncNotifier<ComingUpState> {
  @override
  Future<ComingUpState> build() async {
    final today = await ref.watch(todayProvider.future);
    final cards = await ref.watch(cardsProvider.future);
    final circles = await ref.watch(circlesByPersonProvider.future);
    final photos = await ref.watch(photosDirectoryProvider.future);
    final entries = upcoming(cards, today);
    final phones = await _phones(entries);
    final settings = ref.read(settingsRepositoryProvider);
    final seen = await settings.readFlag(SettingsFlag.pagingSeen);
    final front = entries.isEmpty ? null : entries.first;
    final celebrates =
        front != null &&
        front.daysAway == 0 &&
        (front.card.occasion.kind == OccasionKind.birthday ||
            front.card.occasion.kind == OccasionKind.anniversary);
    final balloonsPending =
        celebrates && await settings.readCelebratedOn() != today;
    return ComingUpState(
      cards: [
        for (final entry in entries)
          CardView.from(entry, circles, photosDirectory: photos),
      ],
      today: today,
      hintPending: !seen,
      balloonsPending: balloonsPending,
      phones: phones,
    );
  }

  /// Read from Contacts only for today's cards, without asking; an "In
  /// memory" card has none (story 4.4).
  Future<Map<String, List<DayPhone>>> _phones(List<Upcoming> entries) async {
    final contacts = ref.read(contactsServiceProvider);
    final phones = <String, List<DayPhone>>{};
    for (final entry in entries) {
      if (entry.daysAway != 0) break;
      if (entry.card.occasion.kind == OccasionKind.memorial) continue;
      final found = <DayPhone>[];
      for (final person in entry.card.people) {
        final id = person.contactId;
        if (id == null) continue;
        try {
          if (await contacts.phoneOf(id) case final number?) {
            found.add((name: person.name, number: number));
          }
        } on Exception {
          continue;
        }
      }
      if (found.isNotEmpty) phones[entry.card.occasion.id] = found;
    }
    return phones;
  }

  /// False when the delete failed; the stack follows the cards on success.
  Future<bool> delete(String occasionId) async =>
      ref.read(deleteCardProvider)(occasionId);

  /// Once the balloons have risen, so they rise once a day (D131).
  Future<void> markBalloonsRisen() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(balloonsPending: false));
    await ref.read(settingsRepositoryProvider).writeCelebratedOn(current.today);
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
