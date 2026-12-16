import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/ids.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'circle_sheet_view_model.freezed.dart';

/// A new circle, optionally with a card's people ticked, or an existing one.
typedef CircleSheetTarget = ({String? circleId, List<String> personIds});

@freezed
abstract class CircleSheetState with _$CircleSheetState {
  const factory CircleSheetState({
    /// Everyone, by name.
    required List<Person> people,
    required String name,
    required CardColor color,
    required Set<String> ticked,
    String? circleId,
  }) = _CircleSheetState;

  const CircleSheetState._();

  bool get isNew => circleId == null;

  /// Create and Done need a name (story 1.3).
  bool get canSave => name.trim().isNotEmpty;
}

final circleSheetViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CircleSheetViewModel, CircleSheetState, CircleSheetTarget>(
      CircleSheetViewModel.new,
    );

class CircleSheetViewModel extends AsyncNotifier<CircleSheetState> {
  CircleSheetViewModel(this.target);

  final CircleSheetTarget target;

  @override
  Future<CircleSheetState> build() async {
    // Read once, so ticks and the name don't reset as the data moves.
    final cards = await ref.read(cardRepositoryProvider).loadCards();
    final people =
        <String, Person>{
          for (final card in cards)
            for (final person in card.people) person.id: person,
        }.values.toList()..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    final circleId = target.circleId;
    final circles = await ref.read(circlesProvider.future);
    if (circleId == null) {
      return CircleSheetState(
        people: people,
        name: '',
        // Fewest circles have it, until one is picked (D106).
        color: leastUsedColor(circles.map((c) => c.color)),
        ticked: target.personIds.toSet(),
      );
    }
    final circle = circles.firstWhere((c) => c.id == circleId);
    final byPerson = await ref.read(circlesByPersonProvider.future);
    return CircleSheetState(
      people: people,
      name: circle.name,
      color: circle.color,
      ticked: {
        for (final MapEntry(key: personId, value: circles) in byPerson.entries)
          if (circles.any((c) => c.id == circleId)) personId,
      },
      circleId: circleId,
    );
  }

  void name(String name) => _update((s) => s.copyWith(name: name));

  void color(CardColor color) => _update((s) => s.copyWith(color: color));

  void toggle(String personId) => _update(
    (s) => s.copyWith(
      ticked: s.ticked.contains(personId)
          ? ({...s.ticked}..remove(personId))
          : {...s.ticked, personId},
    ),
  );

  void _update(CircleSheetState Function(CircleSheetState) change) {
    if (state.value case final current?) state = AsyncData(change(current));
  }

  /// Creates or updates the circle; its id when done.
  Future<Result<String>> save() async {
    final current = state.requireValue;
    final repository = ref.read(circleRepositoryProvider);
    final name = current.name.trim();
    final members = [
      for (final person in current.people)
        if (current.ticked.contains(person.id)) person.id,
    ];
    final existing = current.circleId;
    if (existing == null) {
      final circles = await ref.read(circlesProvider.future);
      final circle = Circle(
        id: newId(),
        name: name,
        color: current.color,
        position: circles.isEmpty
            ? 0
            : circles.map((c) => c.position).reduce((a, b) => a > b ? a : b) +
                  1,
      );
      return switch (await repository.createCircle(circle, members)) {
        Ok() => Result.ok(circle.id),
        Err(:final error, :final stackTrace) => Result.err(error, stackTrace),
      };
    }
    return switch (await repository.updateCircle(
      existing,
      name: name,
      color: current.color,
      personIds: members,
    )) {
      Ok() => Result.ok(existing),
      Err(:final error, :final stackTrace) => Result.err(error, stackTrace),
    };
  }
}
