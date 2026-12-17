import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/dates/local_date.dart';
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
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every coming date by month (spec 016, D115). Each month shows one card
/// whole; a tap on another opens it in place, as Wallet does (D119).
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
/// its face, name and countdown, and the open one shows whole with its date.
class AllDatesList extends StatefulWidget {
  const AllDatesList({required this.sections, super.key});

  final List<MonthSection> sections;

  @override
  State<AllDatesList> createState() => _AllDatesListState();
}

class _AllDatesListState extends State<AllDatesList> {
  /// Each month's open card, by the month's first day; a month not here
  /// opens its last card.
  final _open = <LocalDate, String>{};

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
              _Stack(
                cards: cards,
                open: cards.any((c) => c.occasionId == _open[month])
                    ? _open[month]!
                    : cards.last.occasionId,
                onTap: (card) => setState(() => _open[month] = card.occasionId),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A month's cards, each overlapping the one before, later ones on top, as
/// Wallet stacks passes. One card shows whole, the next card tucked over its
/// bottom edge with no gap; a tap on another swaps them in one spring.
class _Stack extends StatelessWidget {
  const _Stack({required this.cards, required this.open, required this.onTap});

  final List<CardView> cards;
  final String open;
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
          TweenAnimationBuilder<double>(
            key: ValueKey(card.occasionId),
            tween: Tween(end: card.occasionId == open ? 1 : 0),
            duration: reduceMotion ? Duration.zero : AppMotion.expandDuration,
            curve: AppMotion.expandCurve,
            builder: (context, t, _) => _Slot(
              reveal: t,
              peek: peek,
              tucked: i < cards.length - 1,
              child: _StackCard(
                card: card,
                reveal: t,
                tucked: i < cards.length - 1,
                onTap: card.occasionId == open ? null : () => onTap(card),
              ),
            ),
          ),
      ],
    );
  }
}

/// Shows the top of its card, from [peek] to all of it as [reveal] goes from
/// 0 to 1, clipped to the card's shape. A [tucked] card gives up its bottom
/// corner's height, so the next card covers its rounded edge.
class _Slot extends SingleChildRenderObjectWidget {
  const _Slot({
    required this.reveal,
    required this.peek,
    required this.tucked,
    required super.child,
  });

  final double reveal;
  final double peek;
  final bool tucked;

  @override
  _RenderSlot createRenderObject(BuildContext context) =>
      _RenderSlot(reveal, peek, tucked);

  @override
  void updateRenderObject(BuildContext context, _RenderSlot renderObject) =>
      renderObject
        ..reveal = reveal
        ..peek = peek
        ..tucked = tucked;
}

class _RenderSlot extends RenderProxyBox {
  _RenderSlot(this._reveal, this._peek, this._tucked);

  double _reveal;
  set reveal(double value) {
    if (value == _reveal) return;
    _reveal = value;
    markNeedsLayout();
  }

  double _peek;
  set peek(double value) {
    if (value == _peek) return;
    _peek = value;
    markNeedsLayout();
  }

  bool _tucked;
  set tucked(bool value) {
    if (value == _tucked) return;
    _tucked = value;
    markNeedsLayout();
  }

  static const _corner = AppRadii.sheet;
  var _shown = 0.0;
  final _clip = LayerHandle<ClipRRectLayer>();

  @override
  void performLayout() {
    final child = this.child!;
    final folded = _peek + (_tucked ? _corner.y : 0);
    child.layout(
      BoxConstraints(
        minWidth: constraints.maxWidth,
        maxWidth: constraints.maxWidth,
        minHeight: folded,
      ),
      parentUsesSize: true,
    );
    final whole = child.size.height;
    _shown = math.max(folded, folded + (whole - folded) * _reveal);
    size = constraints.constrain(
      Size(constraints.maxWidth, _shown - (_tucked ? _corner.y : 0)),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final shape = RRect.fromRectAndRadius(
      Offset.zero & Size(size.width, _shown),
      _corner,
    );
    _clip.layer = context.pushClipRRect(
      needsCompositing,
      offset,
      shape.outerRect,
      shape,
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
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
/// away; opened, its date tile, what it means and the weekday.
class _StackCard extends StatefulWidget {
  const _StackCard({
    required this.card,
    required this.reveal,
    required this.tucked,
    this.onTap,
  });

  final CardView card;

  /// 0 shows the line under the name, 1 the date tile and what it means.
  final double reveal;

  /// Lies under the next card, so its content keeps clear of that card's edge.
  final bool tucked;

  /// Null for the card open in its month.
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
    final line = (1 - widget.reveal).clamp(0.0, 1.0);
    final under = widget.tucked
        ? AppRadii.sheet.y * widget.reveal.clamp(0.0, 1.0)
        : 0.0;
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
              else if (line > 0)
                ClipRect(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    heightFactor: line,
                    child: Opacity(
                      opacity: line,
                      child: Text(
                        words.allDatesLine(card),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: secondary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (!stacked) countdown,
      ],
    );
    final body = Padding(
      padding: const EdgeInsets.all(AppSpacing.s + AppSpacing.xs)
          .copyWith(bottom: AppSpacing.s + AppSpacing.xs + under),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.m,
        children: [
          header,
          if (widget.reveal > 0)
            Opacity(
              opacity: widget.reveal.clamp(0, 1),
              child: Row(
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
            ),
        ],
      ),
    );
    return Semantics(
      container: true,
      button: widget.onTap != null,
      expanded: widget.onTap == null,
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
