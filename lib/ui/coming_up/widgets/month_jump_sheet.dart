import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:material_ui/material_ui.dart';

/// The next twelve months from [today]'s, each with how many of [cards]
/// fall in it; returns the month picked, as its first day (spec 011 story 2).
Future<LocalDate?> showMonthJump(
  BuildContext context, {
  required LocalDate today,
  required List<CardView> cards,
}) => showModalBottomSheet<LocalDate>(
  context: context,
  useSafeArea: true,
  showDragHandle: Theme.of(context).platform != TargetPlatform.iOS,
  builder: (context) => _MonthJump(today: today, cards: cards),
);

/// The first days of the [AppSizes.monthsShown] months from [today]'s.
List<LocalDate> monthsFrom(LocalDate today) => [
  for (var i = 0; i < AppSizes.monthsShown; i++)
    LocalDate(
      today.year + (today.month - 1 + i) ~/ 12,
      (today.month - 1 + i) % 12 + 1,
      1,
    ),
];

class _MonthJump extends StatelessWidget {
  const _MonthJump({required this.today, required this.cards});

  final LocalDate today;
  final List<CardView> cards;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final words = CardWords.of(context);
    final theme = Theme.of(context);
    final apple = theme.platform == TargetPlatform.iOS;
    final title = Semantics(
      header: true,
      child: Text(strings.jumpToMonth, style: AppText.of(context).sheetTitle),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        0,
        AppSpacing.m,
        AppSpacing.m,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (apple)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
              child: Row(
                children: [
                  Expanded(child: title),
                  BarCloseButton(
                    label: strings.closeButton,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.m),
              child: title,
            ),
          Flexible(
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: AppSizes.monthColumns,
              mainAxisSpacing: AppSpacing.s,
              crossAxisSpacing: AppSpacing.s,
              childAspectRatio: _aspect(context),
              children: [
                for (final first in monthsFrom(today))
                  _MonthTile(
                    name: words.month(first),
                    spoken: words.yearMonth(first),
                    count: cards
                        .where(
                          (c) =>
                              c.on.year == first.year &&
                              c.on.month == first.month,
                        )
                        .length,
                    onTap: () => Navigator.of(context).pop(first),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Tiles grow with the text so names never clip at large sizes.
  double _aspect(BuildContext context) {
    final width =
        (MediaQuery.sizeOf(context).width -
            2 * AppSpacing.m -
            (AppSizes.monthColumns - 1) * AppSpacing.s) /
        AppSizes.monthColumns;
    final height = MediaQuery.textScalerOf(context).scale(AppSizes.monthTile);
    return width / height;
  }
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({
    required this.name,
    required this.spoken,
    required this.count,
    required this.onTap,
  });

  final String name;
  final String spoken;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    final dates = strings.monthDates(count);
    final enabled = count > 0;
    final tile = Material(
      color: ink.withValues(alpha: AppDepth.hairline),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(AppRadii.tile),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // A month's name is never cut; it shrinks to its tile instead.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  maxLines: 1,
                  style: theme.textTheme.titleMedium?.copyWith(color: ink),
                ),
              ),
              Text(
                dates,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: ink.withValues(alpha: AppColors.secondaryInkAlpha),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: strings.monthTileLabel(spoken, dates),
      excludeSemantics: true,
      child: Opacity(opacity: enabled ? 1 : AppColors.dimmedAlpha, child: tile),
    );
  }
}
