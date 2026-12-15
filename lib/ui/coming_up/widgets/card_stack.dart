import 'dart:async';

import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/coming_up/widgets/deck_physics.dart';
import 'package:datebook/ui/coming_up/widgets/riffle.dart';
import 'package:datebook/ui/coming_up/widgets/stack_layout.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_hero.dart';
import 'package:datebook/ui/core/ui/card_size.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/closing_card.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Moves one or more cards as the app's own movement: a spring, or a jump
/// with Reduce Motion (D23).
void moveDeck(
  BuildContext context,
  PageController controller,
  int page, {
  required int lastIndex,
}) {
  final target = page.clamp(0, lastIndex);
  if (MediaQuery.disableAnimationsOf(context)) {
    controller.jumpToPage(target);
  } else {
    unawaited(
      controller.animateToPage(
        target,
        duration: AppMotion.settleDuration,
        curve: AppMotion.settleCurve,
      ),
    );
  }
}

/// The deck: a [PageView] of invisible pages that carry input and semantics,
/// over cards drawn from the page value alone (plan, approach).
class CardStack extends StatefulWidget {
  const CardStack({
    required this.cards,
    required this.controller,
    required this.onIndexChanged,
    this.onOpen,
    this.onAction,
    super.key,
  });

  final List<CardView> cards;
  final PageController controller;

  /// The front card's index, which moves at half a page.
  final ValueChanged<int> onIndexChanged;

  final ValueChanged<CardView>? onOpen;

  /// A hold-menu action or its screen-reader action (spec 006 story 2).
  final void Function(CardView card, CardAction action)? onAction;

  @override
  State<CardStack> createState() => CardStackState();
}

class CardStackState extends State<CardStack> with TickerProviderStateMixin {
  late final _riffle = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _land(haptic: true);
    });
  late final _fade = AnimationController(vsync: this, duration: AppMotion.fade)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _land(haptic: true);
    });
  List<int>? _dealing;
  var _timing = RiffleTiming.forCards(0);
  int? _fadingFrom;
  var _sideBySide = false;
  final _ghostScroll = <int, ScrollController>{};
  final _deckScroll = <int, ScrollController>{};
  var _dragStartPage = 0.0;
  var _dragging = false;
  int? _pressed;
  int? _focused;

  int get _lastIndex => widget.cards.length;

  double get _page {
    final controller = widget.controller;
    if (controller.hasClients && controller.position.hasContentDimensions) {
      return controller.page ?? controller.initialPage.toDouble();
    }
    return controller.initialPage.toDouble();
  }

  @override
  void dispose() {
    _riffle.dispose();
    _fade.dispose();
    for (final controller in [..._ghostScroll.values, ..._deckScroll.values]) {
      controller.dispose();
    }
    super.dispose();
  }

  ScrollController _ghostFor(int index) => _ghostScroll.putIfAbsent(index, () {
    final ghost = ScrollController();
    ghost.addListener(() {
      final deck = _deckScroll[index];
      if (deck != null && deck.hasClients) deck.jumpTo(ghost.offset);
    });
    return ghost;
  });

  ScrollController _deckFor(int index) =>
      _deckScroll.putIfAbsent(index, ScrollController.new);

  bool get _gathering => _dealing != null || _fadingFrom != null;

  /// Gathers the deck back to the first card: the riffle, or a cross-fade
  /// with Reduce Motion (story 3).
  void backToToday() {
    final controller = widget.controller;
    if (!controller.hasClients || _gathering) return;
    final front = _page.round();
    if (front <= 0) {
      _goTo(0);
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _fadingFrom = front);
      controller.jumpToPage(0);
      unawaited(_fade.forward(from: 0));
      return;
    }
    final dealing = riffleIndices(front);
    setState(() {
      _dealing = dealing;
      _timing = RiffleTiming.forCards(dealing.length);
    });
    _riffle.duration = _timing.total;
    unawaited(_riffle.forward(from: 0));
  }

  /// A touch during the riffle puts the first card in front at once (S3.4).
  void interrupt() {
    if (!_gathering) return;
    _riffle.stop();
    _fade.stop();
    _land(haptic: false);
  }

  void _land({required bool haptic}) {
    if (!mounted) return;
    if (_dealing != null) widget.controller.jumpToPage(0);
    setState(() {
      _dealing = null;
      _fadingFrom = null;
    });
    if (haptic) unawaited(AppHaptics.riffleLanded());
  }

  void _goTo(int page) =>
      moveDeck(context, widget.controller, page, lastIndex: _lastIndex);

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.horizontal) {
      return false;
    }
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _dragging = true;
      _dragStartPage = _page;
      setState(() => _pressed = null);
    } else if (notification is ScrollEndNotification) {
      _dragging = false;
    }
    return false;
  }

  void _onPageChanged(int index) {
    if (_dragging) unawaited(AppHaptics.threshold());
    widget.onIndexChanged(index);
  }

  @override
  Widget build(BuildContext context) {
    final android = Theme.of(context).platform == TargetPlatform.android;
    return LayoutBuilder(
      builder: (context, box) {
        final behind = behindCountFor(MediaQuery.sizeOf(context).height);
        final rect = cardRect(box.biggest, behindCount: behind);
        final geometry = StackGeometry.forCard(rect, behindCount: behind);
        final sideBySide = behind == 1;
        _sideBySide = sideBySide;

        Widget stack = Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: widget.controller,
                    builder: (context, _) => _deck(rect, geometry, sideBySide),
                  ),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: rect,
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(overscroll: false),
                  child: PageView.builder(
                    controller: widget.controller,
                    clipBehavior: Clip.none,
                    pageSnapping: false,
                    physics: DeckPhysics(dragStartPage: () => _dragStartPage)
                        .applyTo(
                          ScrollConfiguration.of(context)
                              .getScrollPhysics(context),
                        ),
                    onPageChanged: _onPageChanged,
                    itemCount: widget.cards.length + 1,
                    itemBuilder: (context, index) =>
                        _inputPage(context, index, sideBySide),
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: widget.controller,
              builder: (context, _) => _page > 0.5
                  ? Positioned(
                      left: 0,
                      top: rect.top,
                      width: rect.left,
                      height: rect.height,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _goTo(_page.round() - 1),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            if (_gathering)
              Positioned.fromRect(
                rect: rect,
                child: IgnorePointer(child: ExcludeSemantics(child: _gather())),
              ),
          ],
        );
        if (android) {
          stack = StretchingOverscrollIndicator(
            axisDirection: AxisDirection.right,
            child: stack,
          );
        }
        return stack;
      },
    );
  }

  Widget _gather() {
    final from = _fadingFrom;
    if (from != null) {
      return FadeTransition(
        opacity: ReverseAnimation(_fade),
        child: _restingCard(from),
      );
    }
    return RiffleOverlay(
      animation: _riffle,
      timing: _timing,
      cards: [for (final index in _dealing!) _restingCard(index)],
    );
  }

  Widget _restingCard(int index) => index == _lastIndex
      ? ClosingCard(count: widget.cards.length)
      : DateCard(card: widget.cards[index], sideBySide: _sideBySide);

  Widget _deck(Rect rect, StackGeometry geometry, bool sideBySide) {
    final page = _page;
    final clamped = page.clamp(0.0, _lastIndex.toDouble());
    final shift = deckShift(
      page: page,
      lastIndex: _lastIndex,
      pageWidth: rect.width,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final index in paintOrder(
          page: clamped,
          itemCount: _lastIndex + 1,
          geometry: geometry,
        ))
          _placed(
            index,
            placeCard(index: index, page: clamped, geometry: geometry)!,
            rect.shift(Offset(shift, 0)),
            sideBySide,
          ),
      ],
    );
  }

  Widget _placed(
    int index,
    CardPlacement placement,
    Rect rest,
    bool sideBySide,
  ) {
    final Widget card = index == _lastIndex
        ? ClosingCard(count: widget.cards.length)
        : _heroIfFront(
            index,
            DateCard(
              card: widget.cards[index],
              depthMix: placement.depthMix,
              pressed: _pressed == index,
              focused: _focused == index,
              sideBySide: sideBySide,
              scrollController: _deckFor(index),
              physics: const NeverScrollableScrollPhysics(),
            ),
          );
    return Positioned.fromRect(
      key: ValueKey(
        index == _lastIndex ? 'closing' : widget.cards[index].occasionId,
      ),
      rect: rest.shift(placement.offset),
      child: card,
    );
  }

  /// Only the front card grows into the detail, so a tag is never shared.
  Widget _heroIfFront(int index, Widget card) => index == _page.round()
      ? CardHero(occasionId: widget.cards[index].occasionId, child: card)
      : card;

  /// The invisible page: a laid-out copy of the card for hit testing and
  /// scrolling at large text, and the card's semantics (FR-003).
  Widget _inputPage(BuildContext context, int index, bool sideBySide) {
    if (index == _lastIndex) {
      return Visibility.maintain(
        visible: false,
        child: Semantics(
          container: true,
          child: ClosingCard(
            count: widget.cards.length,
            onBackToToday: backToToday,
          ),
        ),
      );
    }
    final strings = AppLocalizations.of(context);
    final card = widget.cards[index];
    final onOpen = widget.onOpen;
    final onAction = widget.onAction;
    Widget page({required bool lifted}) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: (_) => setState(() => _pressed = index),
      onTapUp: (_) => setState(() => _pressed = null),
      onTapCancel: () => setState(() => _pressed = null),
      onTap: onOpen == null ? null : () => onOpen(card),
      child: lifted
          ? DateCard(card: card, sideBySide: sideBySide)
          : Visibility.maintain(
              visible: false,
              child: DateCard(
                card: card,
                sideBySide: sideBySide,
                scrollController: _ghostFor(index),
              ),
            ),
    );
    return Focus(
      onFocusChange: (focused) =>
          setState(() => _focused = focused ? index : null),
      child: Semantics(
        container: true,
        label: CardWords.of(context).sentence(card),
        onTap: onOpen == null ? null : () => onOpen(card),
        onTapHint: onOpen == null ? null : strings.cardActionOpen,
        customSemanticsActions: {
          CustomSemanticsAction(label: strings.cardActionNext): () =>
              _goTo(index + 1),
          if (index > 0)
            CustomSemanticsAction(label: strings.cardActionPrevious): () =>
                _goTo(index - 1),
          if (onAction != null)
            for (final action in CardAction.values)
              if (action.enabled)
                CustomSemanticsAction(label: action.label(strings)): () =>
                    onAction(card, action),
        },
        child: onAction == null
            ? page(lifted: false)
            : CardActionsMenu(
                onSelected: (action) => onAction(card, action),
                builder: (context, {required lifted}) => page(lifted: lifted),
              ),
      ),
    );
  }
}
