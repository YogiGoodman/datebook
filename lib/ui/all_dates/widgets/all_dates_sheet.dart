import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/all_dates/view_models/all_dates_view_model.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/date_tile.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every coming date by month (spec 016, D115). A tap on a card opens it in
/// place within its month, as Wallet does (D119).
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
                Expanded(child: AllDatesList(sections: sections)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Each month's name and count over its cards as a stack: every card shows
/// its face, name and countdown, and the last shows whole with its date.
class AllDatesList extends StatefulWidget {
  const AllDatesList({required this.sections, super.key});

  final List<MonthSection> sections;

  @override
  State<AllDatesList> createState() => _AllDatesListState();
}

class _AllDatesListState extends State<AllDatesList> {
  /// The one card open in place; null when every stack is folded.
  String? _open;

  void _toggle(CardView card) =>
      setState(() => _open = _open == card.occasionId ? null : card.occasionId);

  @override
  Widget build(BuildContext context) {
    final sections = widget.sections;
    final strings = AppLocalizations.of(context);
    final words = CardWords.of(context);
    final theme = Theme.of(context);
    final firstYear = sections.isEmpty ? 0 : sections.first.month.year;
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        AppSpacing.l + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: sections.length,
      itemBuilder: (context, i) {
        final (:month, :cards) = sections[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s,
                  vertical: AppSpacing.s,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          month.year == firstYear
                              ? words.monthName(month)
                              : words.yearMonth(month),
                          style: AppText.of(context).screenTitle,
                        ),
                      ),
                    ),
                    Text(
                      strings.allDatesMonthCount(cards.length),
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: FormColors.secondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              _Stack(cards: cards, open: _open, onTap: _toggle),
            ],
          ),
        );
      },
    );
  }
}

/// A month's cards, each overlapping the one before, later ones on top. The
/// last card, and the one open, show whole; the next card starts below it.
class _Stack extends StatelessWidget {
  const _Stack({required this.cards, required this.open, required this.onTap});

  final List<CardView> cards;
  final String? open;
  final ValueChanged<CardView> onTap;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    const padding = AppSpacing.s + AppSpacing.xs;
    final peek =
        2 * padding + scaler.scale(AppSizes.allDatesPeek - 2 * padding);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in cards.indexed)
          AnimatedSize(
            duration: reduceMotion ? Duration.zero : AppMotion.settleDuration,
            curve: AppMotion.expandCurve,
            alignment: Alignment.topCenter,
            child: switch ((i == cards.length - 1, card.occasionId == open)) {
              (true, _) => _StackCard(card: card, whole: true, open: false),
              (false, true) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: _StackCard(
                  card: card,
                  whole: true,
                  open: true,
                  onTap: () => onTap(card),
                ),
              ),
              _ => SizedBox(
                height: peek,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  maxHeight: peek + AppRadii.sheet.y,
                  child: SizedBox(
                    height: peek + AppRadii.sheet.y,
                    child: _StackCard(
                      card: card,
                      whole: false,
                      open: false,
                      onTap: () => onTap(card),
                    ),
                  ),
                ),
              ),
            },
          ),
      ],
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

/// One card in a stack: the face, the names, what and when, and how far
/// away; the last card adds its date tile, what it means and the weekday.
class _StackCard extends StatefulWidget {
  const _StackCard({
    required this.card,
    required this.whole,
    required this.open,
    this.onTap,
  });

  final CardView card;
  final bool whole;

  /// Opened by a tap, so a screen reader says it is expanded.
  final bool open;

  /// Null for a month's last card, which always shows whole.
  final VoidCallback? onTap;

  @override
  State<_StackCard> createState() => _StackCardState();
}

class _StackCardState extends State<_StackCard> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final words = CardWords.of(context);
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final palette = CardPalette.of(card.color);
    final fill = palette.fill(brightness);
    final ink = palette.ink(brightness);
    final secondary = ink.withValues(alpha: AppColors.secondaryInkAlpha);
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >=
        AppSizes.allDatesStackScale;
    final countdown = Text(
      words.countdown(card.daysAway),
      style: theme.textTheme.labelLarge!.copyWith(
        color: ink,
        fontWeight: FontWeight.w600,
      ),
    );
    final header = Row(
      spacing: AppSpacing.m,
      children: [
        FaceSphere(
          initials: CardWords.initials(card.names),
          photo: card.photo,
          colors: palette.sphere(brightness),
          size: AppSizes.allDatesSphere,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                words.names(card),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (stacked)
                countdown
              else if (!widget.whole)
                Text(
                  words.allDatesLine(card),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium!.copyWith(color: secondary),
                ),
            ],
          ),
        ),
        if (!stacked) countdown,
      ],
    );
    final body = Padding(
      padding: const EdgeInsets.all(AppSpacing.s + AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.m,
        children: [
          header,
          if (widget.whole)
            Row(
              spacing: AppSpacing.m,
              children: [
                DateTile(
                  month: words.tileMonth(card.on),
                  day: words.tileDay(card.on),
                  fill: Color.lerp(
                    fill,
                    theme.scaffoldBackgroundColor,
                    AppDepth.tile,
                  )!,
                  ink: ink,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        words.meaning(card),
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        words.detail(card),
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
    return Semantics(
      container: true,
      button: widget.onTap != null,
      expanded: widget.onTap == null ? null : widget.open,
      label: words.sentence(card),
      onTap: widget.onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? AppMotion.pressedScale : 1,
          duration: AppMotion.press,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: const BorderRadius.all(AppRadii.sheet),
              boxShadow: AppShadows.card,
            ),
            child: body,
          ),
        ),
      ),
    );
  }
}
