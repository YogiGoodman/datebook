import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/localization/formatting.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:datebook/ui/core/ui/pick_sheet.dart';
import 'package:datebook/ui/core/ui/preview_tile.dart';
import 'package:datebook/ui/export/view_models/export_view_model.dart';
import 'package:datebook/ui/export/widgets/export_format_menu.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Export's grid: every card ticked, circle filters, Include photos for a
/// Datebook file, and Export to the share sheet (spec 013, journey 8).
class ExportSheet extends ConsumerStatefulWidget {
  const ExportSheet({required this.format, super.key});

  final ExportFormat format;

  @override
  ConsumerState<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<ExportSheet> {
  final _bar = GlobalKey();

  Future<void> _export() async {
    final strings = AppLocalizations.of(context);
    final note = Note.of(context);
    final box = _bar.currentContext?.findRenderObject() as RenderBox?;
    final origin = box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final result = await ref
        .read(exportViewModelProvider(widget.format).notifier)
        .export(origin: origin);
    if (result is Err) {
      note.show(strings.exportFailed, failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final provider = exportViewModelProvider(widget.format);
    final state = ref.watch(provider).value;
    final viewModel = ref.read(provider.notifier);
    final allTicked =
        state != null && state.ticked.length == state.cards.length;
    final empty = state != null && state.cards.isEmpty;

    return CupertinoUserInterfaceLevel(
      data: CupertinoUserInterfaceLevelData.elevated,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: FormColors.sheet(context),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PickTopBar(
                  title: exportFormatName(strings, widget.format),
                  selectLabel: state == null || empty
                      ? null
                      : allTicked
                      ? strings.selectNone
                      : strings.selectAll,
                  onSelect: () => viewModel.selectAll(all: !allTicked),
                ),
                Expanded(
                  child: state == null
                      ? const SizedBox.shrink()
                      : empty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.l),
                            child: Text(
                              strings.exportEmpty,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        )
                      : _grid(context, state, viewModel),
                ),
                if (state != null && !empty) ...[
                  if (widget.format == ExportFormat.datebook)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.m,
                      ),
                      child: FieldGroup(
                        children: [
                          SwitchRow(
                            title: strings.exportPhotos,
                            subtitle: strings.exportPhotosLine,
                            value: state.includePhotos,
                            onChanged: (on) => viewModel.includePhotos(on: on),
                          ),
                        ],
                      ),
                    ),
                  KeyedSubtree(
                    key: _bar,
                    child: PickBottomBar(
                      status: strings.importSelected(
                        state.ticked.length,
                        state.cards.length,
                      ),
                      action: strings.exportButton(state.ticked.length),
                      onPressed: state.ticked.isEmpty || state.exporting
                          ? null
                          : () => unawaited(_export()),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _grid(
    BuildContext context,
    ExportState state,
    ExportViewModel viewModel,
  ) {
    final strings = AppLocalizations.of(context);
    final words = CardWords.of(context);
    final leftOut = state.leftOut;
    return PickGrid(
      count: state.cards.length,
      header: state.circles.isEmpty
          ? null
          : _Filters(state: state, onFilter: viewModel.filter),
      footer: leftOut > 0 ? strings.exportLeftOut(leftOut) : null,
      tile: (i) {
        final card = state.cards[i];
        final occasion = card.occasion;
        final names = [for (final p in card.people) p.name];
        return PreviewTile(
          names: joinNames(strings, names),
          initials: CardWords.initials(names),
          meaning: occasion.kind == OccasionKind.other
              ? occasion.label ?? ''
              : words.kindName(occasion.kind),
          date: words.editorDate(occasion.month, occasion.day, occasion.year),
          color: CardPalette.of(card.people.first.color),
          ticked: state.ticked.contains(occasion.id),
          onToggle: () {
            unawaited(AppHaptics.selection());
            viewModel.toggle(occasion.id);
          },
        );
      },
    );
  }
}

/// All, then each circle: a choice ticks only that circle's cards (story
/// 3.1); one is chosen at a time.
class _Filters extends StatelessWidget {
  const _Filters({required this.state, required this.onFilter});

  final ExportState state;
  final ValueChanged<String?> onFilter;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    Widget chip(String label, String? id) => ChoiceChip(
      label: Text(label),
      showCheckmark: false,
      selected: state.filter == id,
      onSelected: (_) {
        unawaited(AppHaptics.selection());
        onFilter(id);
      },
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        0,
      ),
      child: Row(
        spacing: AppSpacing.s,
        children: [
          chip(strings.exportAllFilter, null),
          for (final circle in state.circles) chip(circle.name, circle.id),
        ],
      ),
    );
  }
}
