import 'package:datebook/config/dependencies.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/contract/duplicates.dart';
import 'package:datebook/domain/contract/import_plan.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/ids.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'import_view_model.freezed.dart';

/// Where a preview came from, for its title.
enum ImportSource { contacts, calendar, file }

typedef ImportRequest = ({ImportSource source, ImportPreview preview});

@freezed
abstract class ImportState with _$ImportState {
  const factory ImportState({
    required ImportPreview preview,
    required List<PreviewMatch> matches,

    /// Indices into the preview's cards.
    required Set<int> ticked,

    /// Each person's colour, by `personKey`, as it will be saved.
    required Map<String, CardColor> colors,
    @Default(false) bool saving,
  }) = _ImportState;

  const ImportState._();

  int get total => preview.cards.length;
}

final importViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ImportViewModel, ImportState, ImportRequest>(ImportViewModel.new);

/// The preview's ticks and Add (spec 012 stories 1.2 and 1.3).
class ImportViewModel extends AsyncNotifier<ImportState> {
  ImportViewModel(this.request);

  final ImportRequest request;

  @override
  Future<ImportState> build() async {
    final existing = await ref.read(cardsProvider.future);
    final matches = matchPreview(request.preview.cards, existing);
    return ImportState(
      preview: request.preview,
      matches: matches,
      colors: previewColors(request.preview, [
        for (final card in existing)
          for (final person in card.people) person.color,
      ]),
      ticked: {
        for (final (i, match) in matches.indexed)
          if (match != PreviewMatch.likelyDuplicate) i,
      },
    );
  }

  void toggle(int index) {
    final current = state.value;
    if (current == null || current.saving) return;
    final ticked = {...current.ticked};
    if (!ticked.remove(index)) ticked.add(index);
    state = AsyncData(current.copyWith(ticked: ticked));
  }

  void selectAll({required bool all}) {
    final current = state.value;
    if (current == null || current.saving) return;
    state = AsyncData(
      current.copyWith(
        ticked: all ? {for (var i = 0; i < current.total; i++) i} : {},
      ),
    );
  }

  /// Saves the ticked cards in one transaction; the soonest one's id, to
  /// bring to the front.
  Future<Result<String>> add() async {
    final current = state.value;
    if (current == null || current.ticked.isEmpty) {
      return Result.err(StateError('nothing ticked'));
    }
    state = AsyncData(current.copyWith(saving: true));
    final preview = current.preview;
    final picked = [
      for (final (i, card) in preview.cards.indexed)
        if (current.ticked.contains(i)) card,
    ];
    final photos = ref.read(photoRepositoryProvider);
    final photoNames = <String, String>{};
    for (final path in {
      for (final card in picked) ...[
        for (final person in card.people) ?person.photo,
        ?card.photo,
      ],
    }) {
      if (preview.photos[path] case final bytes?) {
        if (await photos.store(bytes) case Ok(:final value)) {
          photoNames[path] = value;
        }
      }
    }
    final existing = await ref.read(cardsProvider.future);
    final plan = planImport(
      preview,
      picked,
      peopleColors: [
        for (final card in existing)
          for (final person in card.people) person.color,
      ],
      existingCircles: await ref.read(circlesProvider.future),
      newId: newId,
      photoNames: photoNames,
      remindByDefault: await ref
          .read(settingsRepositoryProvider)
          .readFlag(SettingsFlag.dayBeforeByDefault),
    );
    final saved = await ref
        .read(cardRepositoryProvider)
        .importCards(plan.cards, circles: plan.circles);
    if (!ref.mounted) return const Result.ok('');
    if (saved case Err(:final error, :final stackTrace)) {
      state = AsyncData(current);
      return Result.err(error, stackTrace);
    }
    final today = await ref.read(todayProvider.future);
    return Result.ok(upcoming(plan.cards, today).first.card.occasion.id);
  }
}
