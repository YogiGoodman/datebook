import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/contract/duplicates.dart';
import 'package:datebook/domain/contract/import_plan.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/localization/formatting.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/pick_sheet.dart';
import 'package:datebook/ui/core/ui/preview_tile.dart';
import 'package:datebook/ui/import/view_models/import_view_model.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The import preview: every card a source offers, ticked or not, and Add
/// (spec 012 stories 1.2 and 1.3, journey 1).
class ImportSheet extends ConsumerWidget {
  const ImportSheet({required this.request, super.key});

  final ImportRequest request;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final viewModel = ref.read(importViewModelProvider(request).notifier);
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final saved = await viewModel.add();
    switch (saved) {
      case Ok(:final value):
        unawaited(AppHaptics.saved());
        router.go(Routes.comingUpAt(value, imported: true));
      case Err():
        messenger.showSnackBar(SnackBar(content: Text(strings.importFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final provider = importViewModelProvider(request);
    final state = ref.watch(provider).value;
    final viewModel = ref.read(provider.notifier);
    final title = switch (request.source) {
      ImportSource.contacts => strings.importTitleContacts,
      ImportSource.calendar => strings.importTitleCalendar,
      ImportSource.file => strings.importTitleFile,
    };
    final preview = request.preview;
    final message = switch (preview) {
      ImportPreview(problem: ImportProblem.unreadable) =>
        strings.importUnreadable,
      ImportPreview(problem: ImportProblem.newerVersion, :final appVersion?) =>
        strings.importNewerVersion(appVersion),
      ImportPreview(problem: ImportProblem.newerVersion) => strings.importNewer,
      ImportPreview(cards: []) when request.source == ImportSource.contacts =>
        strings.importEmptyContacts,
      ImportPreview(cards: []) => strings.importEmptyFile,
      _ => null,
    };
    final allTicked = state != null && state.ticked.length == state.total;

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
                  title: title,
                  selectLabel: message != null || state == null
                      ? null
                      : allTicked
                      ? strings.selectNone
                      : strings.selectAll,
                  onSelect: () => viewModel.selectAll(all: !allTicked),
                ),
                Expanded(
                  child: message != null
                      ? _Message(text: message)
                      : state == null
                      ? const SizedBox.shrink()
                      : _grid(context, state, (i) {
                          unawaited(AppHaptics.selection());
                          viewModel.toggle(i);
                        }),
                ),
                if (message == null && state != null)
                  PickBottomBar(
                    status: strings.importSelected(
                      state.ticked.length,
                      state.total,
                    ),
                    action: strings.importAdd(state.ticked.length),
                    onPressed: state.ticked.isEmpty || state.saving
                        ? null
                        : () => unawaited(_add(context, ref)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _grid(
  BuildContext context,
  ImportState state,
  ValueChanged<int> onToggle,
) {
  final strings = AppLocalizations.of(context);
  final words = CardWords.of(context);
  final cards = state.preview.cards;
  final skipped = state.preview.skipped;
  return PickGrid(
    count: cards.length,
    footer: skipped > 0 ? strings.importSkipped(skipped) : null,
    tile: (i) {
      final card = cards[i];
      final names = [for (final p in card.people) p.name];
      return PreviewTile(
        names: joinNames(strings, names),
        initials: CardWords.initials(names),
        meaning: card.kind == OccasionKind.other
            ? card.label ?? ''
            : words.kindName(card.kind),
        date: words.editorDate(card.month, card.day, card.year),
        color: CardPalette.of(state.colors[personKey(card.people.first)]!),
        ticked: state.ticked.contains(i),
        note: switch (state.matches[i]) {
          PreviewMatch.likelyDuplicate => strings.importDuplicate,
          PreviewMatch.updates => strings.importUpdates,
          PreviewMatch.fresh => null,
        },
        onToggle: () => onToggle(i),
      );
    },
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = Text(AppLocalizations.of(context).doneButton);
    void close() => unawaited(Navigator.of(context).maybePop());
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.m,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (theme.platform == TargetPlatform.iOS)
              CupertinoButton(onPressed: close, child: done)
            else
              TextButton(onPressed: close, child: done),
          ],
        ),
      ),
    );
  }
}
