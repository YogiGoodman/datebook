import 'dart:ui';

import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/contract/vcard_writer.dart';
import 'package:datebook/domain/contract/write_export_file.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'export_view_model.freezed.dart';

@freezed
abstract class ExportState with _$ExportState {
  const factory ExportState({
    required ExportFormat format,

    /// Every card, soonest first.
    required List<OccasionCard> cards,
    required List<Circle> circles,

    /// Each circle's people, by circle id.
    required Map<String, Set<String>> members,

    /// Occasion ids.
    required Set<String> ticked,

    /// The circle whose cards were last ticked by the filter; null is All.
    String? filter,
    @Default(false) bool includePhotos,
    @Default(false) bool exporting,
  }) = _ExportState;

  const ExportState._();

  List<OccasionCard> get picked => [
    for (final card in cards)
      if (ticked.contains(card.occasion.id)) card,
  ];

  /// Ticked days a vCard can't carry (FR-003, the plan's vCard rule).
  int get leftOut => format == ExportFormat.vCard ? vCardLeavesOut(picked) : 0;
}

final exportViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ExportViewModel, ExportState, ExportFormat>(ExportViewModel.new);

/// The ticks, the circle filter, Include photos and Export (spec 013).
class ExportViewModel extends AsyncNotifier<ExportState> {
  ExportViewModel(this.format);

  final ExportFormat format;

  @override
  Future<ExportState> build() async {
    final cards = await ref.read(cardsProvider.future);
    final today = await ref.read(todayProvider.future);
    final byPerson = await ref.read(circlesByPersonProvider.future);
    final members = <String, Set<String>>{};
    for (final MapEntry(key: person, value: circles) in byPerson.entries) {
      for (final circle in circles) {
        (members[circle.id] ??= {}).add(person);
      }
    }
    final sorted = [for (final entry in upcoming(cards, today)) entry.card];
    return ExportState(
      format: format,
      cards: sorted,
      circles: [
        for (final circle in await ref.read(circlesProvider.future))
          if (members.containsKey(circle.id)) circle,
      ],
      members: members,
      ticked: {for (final card in sorted) card.occasion.id},
    );
  }

  void toggle(String occasionId) => _update((current) {
    final ticked = {...current.ticked};
    if (!ticked.remove(occasionId)) ticked.add(occasionId);
    return current.copyWith(ticked: ticked);
  });

  void selectAll({required bool all}) => _update(
    (current) => current.copyWith(
      ticked: all ? {for (final c in current.cards) c.occasion.id} : {},
    ),
  );

  /// Ticks only [circleId]'s cards, or every card when null (story 3.1).
  void filter(String? circleId) => _update((current) {
    final people = circleId == null ? null : current.members[circleId] ?? {};
    return current.copyWith(
      filter: circleId,
      ticked: {
        for (final card in current.cards)
          if (people == null || card.people.any((p) => people.contains(p.id)))
            card.occasion.id,
      },
    );
  });

  void includePhotos({required bool on}) =>
      _update((current) => current.copyWith(includePhotos: on));

  /// Writes the ticked cards and opens the share sheet with the file.
  Future<Result<void>> export({Rect? origin}) async {
    final current = state.value;
    if (current == null || current.ticked.isEmpty || current.exporting) {
      return Result.err(StateError('nothing to export'));
    }
    state = AsyncData(current.copyWith(exporting: true));
    final result = await Result.guard(() async {
      final set = ExportSet(
        cards: current.picked,
        circles: [
          for (final circle in current.circles)
            (
              circle: circle,
              memberIds: current.members[circle.id]?.toList() ?? const [],
            ),
        ],
        photos: current.includePhotos && format == ExportFormat.datebook
            ? await _photos(current.picked)
            : const {},
        exportedAt: ref.read(clockProvider).now(),
        today: await ref.read(todayProvider.future),
        appVersion: await ref.read(appVersionProvider.future),
      );
      await ref
          .read(shareServiceProvider)
          .shareFile(
            set.fileName(format),
            writeExportFile(format, set),
            origin: origin,
          );
    });
    if (ref.mounted) state = AsyncData(current);
    return result;
  }

  Future<Map<String, List<int>>> _photos(List<OccasionCard> cards) async {
    final photos = ref.read(photoRepositoryProvider);
    return {
      for (final card in cards)
        for (final person in card.people)
          if (person.photoPath case final path?)
            person.id: ?await photos.read(path),
      for (final card in cards)
        if (card.occasion.photoPath case final path?)
          card.occasion.id: ?await photos.read(path),
    };
  }

  void _update(ExportState Function(ExportState current) change) {
    final current = state.value;
    if (current == null || current.exporting) return;
    state = AsyncData(change(current));
  }
}
