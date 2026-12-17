import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:material_ui/material_ui.dart';

/// The parts Import's preview and Export's grid share: ✕, the title and
/// Select all; the tiles two to a row; the count and the main button
/// (journeys 1 and 8, D103).
class PickTopBar extends StatelessWidget {
  const PickTopBar({
    required this.title,
    required this.selectLabel,
    required this.onSelect,
    super.key,
  });

  final String title;
  final String? selectLabel;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final label = selectLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal:
            AppSpacing.m - (AppSizes.minTarget - AppSizes.barButton) / 2,
      ),
      child: Row(
        spacing: AppSpacing.s,
        children: [
          BarCloseButton(
            label: strings.closeButton,
            onPressed: () => unawaited(Navigator.of(context).maybePop()),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.of(context).sheetTitle,
              ),
            ),
          ),
          // Keeps the title centred whether or not Select shows.
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: AppSizes.barButton),
            child: label == null
                ? null
                : ios
                ? CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: onSelect,
                    child: Text(label),
                  )
                : TextButton(onPressed: onSelect, child: Text(label)),
          ),
        ],
      ),
    );
  }
}

/// [count] tiles in rows of two, each row as tall as its fuller tile, with
/// optional slivers above and a line below.
class PickGrid extends StatelessWidget {
  const PickGrid({
    required this.count,
    required this.tile,
    this.header,
    this.footer,
    super.key,
  });

  final int count;
  final Widget Function(int index) tile;
  final Widget? header;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final line = footer;
    return CustomScrollView(
      slivers: [
        if (header case final header?) SliverToBoxAdapter(child: header),
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.m),
          sliver: SliverList.separated(
            itemCount: (count / AppSizes.previewColumns).ceil(),
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
            itemBuilder: (context, row) => IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s,
                children: [
                  for (
                    var column = 0;
                    column < AppSizes.previewColumns;
                    column++
                  )
                    Expanded(
                      child: switch (row * AppSizes.previewColumns + column) {
                        final i when i < count => tile(i),
                        _ => const SizedBox.shrink(),
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
        if (line != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              0,
              AppSpacing.m,
              AppSpacing.m,
            ),
            sliver: SliverToBoxAdapter(child: GroupFooter(line)),
          ),
      ],
    );
  }
}

/// "24 of 26 selected" and the main button, dimmed when [onPressed] is null.
class PickBottomBar extends StatelessWidget {
  const PickBottomBar({
    required this.status,
    required this.action,
    required this.onPressed,
    super.key,
  });

  final String status;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final label = Text(action);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        AppSpacing.s,
      ),
      child: Row(
        spacing: AppSpacing.s,
        children: [
          Expanded(child: Text(status)),
          if (ios)
            CupertinoButton.filled(onPressed: onPressed, child: label)
          else
            FilledButton(onPressed: onPressed, child: label),
        ],
      ),
    );
  }
}

/// One line in place of the grid, with Done, which closes the sheet.
class PickMessage extends StatelessWidget {
  const PickMessage({required this.text, super.key});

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
