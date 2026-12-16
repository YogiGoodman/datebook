import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/all_dates/view_models/all_dates_view_model.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every coming date by month, as people (spec 016, D115). Pops with the
/// occasion id of the row tapped.
class AllDatesSheet extends ConsumerWidget {
  const AllDatesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(allDatesViewModelProvider) ?? const [];
    return CupertinoUserInterfaceLevel(
      data: CupertinoUserInterfaceLevelData.elevated,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: FormColors.sheet(context),
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  onClose: () => unawaited(Navigator.of(context).maybePop()),
                ),
                Expanded(
                  child: AllDatesList(
                    sections: sections,
                    onPick: (card) =>
                        Navigator.of(context).pop(card.occasionId),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How many dates, then each month's heading over its rows in one group.
class AllDatesList extends StatelessWidget {
  const AllDatesList({required this.sections, required this.onPick, super.key});

  final List<MonthSection> sections;
  final ValueChanged<CardView> onPick;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final words = CardWords.of(context);
    final apple = Theme.of(context).platform == TargetPlatform.iOS;
    final count = sections.fold(0, (sum, s) => sum + s.cards.length);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.m,
        0,
        AppSpacing.m,
        AppSpacing.l + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: sections.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.l),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: apple ? AppSpacing.m + AppSpacing.xs : AppSpacing.m,
              ),
              child: Text(
                strings.allDatesCount(count),
                style: Theme.of(context).textTheme.bodyMedium!
                    .copyWith(color: FormColors.secondary(context)),
              ),
            ),
          );
        }
        final (:month, :cards) = sections[i - 1];
        final heading = words.yearMonth(month);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: GroupHeader(apple ? heading.toUpperCase() : heading),
              ),
              FieldGroup(
                children: [
                  for (final card in cards)
                    _DateRow(card: card, onTap: () => onPick(card)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal:
            AppSpacing.m - (AppSizes.minTarget - AppSizes.barButton) / 2,
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppSizes.minTarget,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: BarCloseButton(
                label: strings.closeButton,
                onPressed: onClose,
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                strings.allDatesButton,
                textAlign: TextAlign.center,
                style: AppText.of(context).sheetTitle,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.minTarget),
        ],
      ),
    );
  }
}

/// The face, the names, what the date means and when, and how far away it
/// is in a capsule of the card's colour (story 1.3).
class _DateRow extends StatefulWidget {
  const _DateRow({required this.card, required this.onTap});

  final CardView card;
  final VoidCallback onTap;

  @override
  State<_DateRow> createState() => _DateRowState();
}

class _DateRowState extends State<_DateRow> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final words = CardWords.of(context);
    final theme = Theme.of(context);
    final apple = theme.platform == TargetPlatform.iOS;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >=
        AppSizes.allDatesStackScale;
    final lines = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs / 2,
      children: [
        Text(
          words.names(card),
          style: theme.textTheme.bodyLarge!.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          words.allDatesLine(card),
          style: theme.textTheme.bodyMedium!.copyWith(
            color: FormColors.secondary(context),
          ),
        ),
        if (stacked)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: _Countdown(card: card),
          ),
      ],
    );
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s + AppSpacing.xs,
      ),
      child: Row(
        spacing: AppSpacing.m,
        children: [
          _Face(card: card),
          Expanded(child: lines),
          if (!stacked) _Countdown(card: card),
        ],
      ),
    );
    return Semantics(
      container: true,
      button: true,
      label: words.sentence(card),
      onTap: widget.onTap,
      excludeSemantics: true,
      child: apple
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              onTap: widget.onTap,
              child: ColoredBox(
                color: _pressed
                    ? CupertinoColors.systemGrey4.resolveFrom(context)
                    : Colors.transparent,
                child: row,
              ),
            )
          : InkWell(onTap: widget.onTap, child: row),
    );
  }
}

/// The card's own face, with a gap and a ring in the card's colour (D115).
class _Face extends StatelessWidget {
  const _Face({required this.card});

  final CardView card;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final palette = CardPalette.of(card.color);
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: palette.fill(brightness),
          width: AppSizes.allDatesRing,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(
          AppSizes.allDatesRing + AppSizes.allDatesGap,
        ),
        child: FaceSphere(
          initials: CardWords.initials(card.names),
          photo: card.photo,
          colors: palette.sphere(brightness),
          size: AppSizes.allDatesFace,
        ),
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.card});

  final CardView card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = CardPalette.of(card.color);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: palette.fill(theme.brightness),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s + AppSpacing.xs,
          vertical: AppSpacing.xs + AppSpacing.xs / 2,
        ),
        child: Text(
          CardWords.of(context).shortCountdown(card.daysAway),
          style: theme.textTheme.labelLarge!.copyWith(
            color: palette.ink(theme.brightness),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
