import 'dart:math' as math;

import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/countdown_pill.dart';
import 'package:datebook/ui/core/ui/date_tile.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Cards each overlapping the one before, later ones on top, as
/// Wallet stacks passes. One card shows whole, the next card tucked over its
/// bottom edge with no gap; a tap on another swaps them in one spring.
class DateStack extends StatelessWidget {
  const DateStack({
    required this.cards,
    required this.open,
    required this.onTap,
    this.onTapOpen,
    this.actions,
    this.wrap,
    this.wrapSlot,
    this.pillsFrom,
    super.key,
  });

  final List<CardView> cards;

  /// The cards whose countdown pills share one width, such as every month
  /// in All dates; [cards] when null (D133).
  final List<CardView>? pillsFrom;

  static TextStyle pillStyle(ThemeData theme) =>
      theme.textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w600);

  static const pillPadding = EdgeInsetsDirectional.only(
    start: AppSizes.stackPillStart,
    end: AppSizes.stackPillEnd,
    top: AppSizes.stackPillVertical,
    bottom: AppSizes.stackPillVertical,
  );

  /// The occasion id of the card shown whole.
  final String open;

  /// A tap on a folded card; the caller opens it.
  final ValueChanged<CardView> onTap;

  /// A tap on the open card; null leaves it inert.
  final ValueChanged<CardView>? onTapOpen;

  /// A screen reader's actions on a card, such as the hold menu's.
  final Map<CustomSemanticsAction, VoidCallback> Function(CardView card)?
  actions;

  /// Wraps each card, for a hold menu or a hero.
  final Widget Function(CardView card, Widget child)? wrap;

  /// Wraps each card's slot, outside its clip, to move it whole.
  final Widget Function(CardView card, Widget slot)? wrapSlot;

  /// The last card, which a stack opens first, as nothing covers it.
  static String firstOpen(List<CardView> cards) => cards.last.occasionId;

  static Widget _same(CardView card, Widget slot) => slot;

  Widget _wrapped(CardView card, Widget child) =>
      wrap == null ? child : wrap!(card, child);

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    const padding = AppSpacing.s + AppSpacing.xs;
    final peek = 2 * padding + scaler.scale(AppSizes.stackPeek - 2 * padding);
    final words = CardWords.of(context);
    final style = pillStyle(Theme.of(context));
    final direction = Directionality.of(context);
    final pillWidth = (pillsFrom ?? cards)
        .map(
          (card) => CountdownPill.widthOf(
            words.countdown(card.daysAway),
            style: style,
            scaler: scaler,
            direction: direction,
            iconSize: AppSizes.stackKindIcon,
            gap: AppSizes.stackPillGap,
            padding: pillPadding.resolve(direction),
          ),
        )
        .fold(0.0, math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in cards.indexed)
          TweenAnimationBuilder<double>(
            key: ValueKey(card.occasionId),
            tween: Tween(end: card.occasionId == open ? 1 : 0),
            duration: reduceMotion ? Duration.zero : AppMotion.expandDuration,
            curve: AppMotion.expandCurve,
            builder: (context, t, _) => (wrapSlot ?? _same)(
              card,
              _Slot(
                reveal: t,
                peek: peek,
                tucked: i < cards.length - 1,
                child: _wrapped(
                  card,
                  _StackCard(
                    card: card,
                    reveal: t,
                    tucked: i < cards.length - 1,
                    pillWidth: pillWidth,
                    actions: actions?.call(card),
                    onTap: card.occasionId != open
                        ? () => onTap(card)
                        : onTapOpen == null
                        ? null
                        : () => onTapOpen!(card),
                  ),
                ),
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
    // Outside the clip, so it falls on the card above and keeps two cards of
    // one colour apart (D12).
    for (final shadow in AppShadows.card) {
      context.canvas.drawRRect(
        shape.shift(offset + shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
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

/// One card in a stack: the face, the names, what and when, and how far
/// away; opened, its date tile, what it means and the weekday.
class _StackCard extends StatefulWidget {
  const _StackCard({
    required this.card,
    required this.reveal,
    required this.tucked,
    required this.pillWidth,
    this.actions,
    this.onTap,
  });

  final CardView card;

  /// The width every countdown pill in the list shares (D133).
  final double pillWidth;

  /// 0 shows the line under the name, 1 the date tile and what it means.
  final double reveal;

  /// Lies under the next card, so its content keeps clear of that card's edge.
  final bool tucked;

  final Map<CustomSemanticsAction, VoidCallback>? actions;

  /// Null for an open card that does nothing more.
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
        MediaQuery.textScalerOf(context).scale(1) >= AppSizes.stackScale;
    final line = (1 - widget.reveal).clamp(0.0, 1.0);
    final under = widget.tucked
        ? AppRadii.sheet.y * widget.reveal.clamp(0.0, 1.0)
        : 0.0;
    final countdown = CountdownPill(
      label: words.countdown(card.daysAway),
      kind: card.kind,
      ink: ink,
      style: DateStack.pillStyle(theme),
      iconSize: AppSizes.stackKindIcon,
      gap: AppSizes.stackPillGap,
      padding: DateStack.pillPadding,
      // Under the name, at large text, it wraps within the row instead.
      minWidth: stacked ? 0 : widget.pillWidth,
      wraps: stacked,
    );
    final header = Row(
      spacing: AppSpacing.m,
      children: [
        FaceSphere(
          initials: CardWords.initials(card.names),
          photo: card.photo,
          colors: palette.sphere(brightness),
          size: AppSizes.stackSphere,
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
      expanded: widget.reveal >= 1,
      customSemanticsActions: widget.actions,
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
            // A hold menu's preview can be a hair shorter than the card.
            child: UnconstrainedBox(
              constrainedAxis: Axis.horizontal,
              alignment: Alignment.topCenter,
              clipBehavior: Clip.hardEdge,
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}
