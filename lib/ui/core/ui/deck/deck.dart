import 'dart:async';
import 'dart:math' as math;

import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/card_size.dart';
import 'package:datebook/ui/core/ui/deck/deck_physics.dart';
import 'package:datebook/ui/core/ui/deck/riffle.dart';
import 'package:datebook/ui/core/ui/deck/stack_layout.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Moves one or more cards as the app's own movement: a spring, or a jump
/// with Reduce Motion (D23). A long move lands short and springs only the
/// last few cards, so a jump takes the time of a swipe (spec 011).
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
    final from = controller.page?.round() ?? target;
    const reach = AppSizes.riffleMaxCards;
    if ((target - from).abs() > reach) {
      controller.jumpToPage(target > from ? target - reach : target + reach);
    }
    unawaited(
      controller.animateToPage(
        target,
        duration: AppMotion.settleDuration,
        curve: AppMotion.settleCurve,
      ),
    );
  }
}

/// How the deck draws one card where it lies.
typedef DeckLook = ({
  double depthMix,
  bool pressed,
  bool focused,
  bool sideBySide,
  ScrollController? scrollController,
  ScrollPhysics? physics,
});

/// The deck: a [PageView] of invisible pages that carry input and semantics,
/// over cards drawn from the page value alone (spec 005 plan, approach). It
/// holds person cards on Coming up and circle cards on Circles (spec 010
/// FR-003).
class Deck<T> extends StatefulWidget {
  const Deck({
    required this.items,
    required this.controller,
    required this.onIndexChanged,
    required this.keyOf,
    required this.cardBuilder,
    required this.sentence,
    this.ending,
    this.heroBuilder,
    this.onOpen,
    this.semanticActions,
    this.menuBuilder,
    this.turningIn,
    super.key,
  });

  final List<T> items;
  final PageController controller;

  /// The front card's index, which moves at half a page.
  final ValueChanged<int> onIndexChanged;

  final String Function(T item) keyOf;
  final Widget Function(BuildContext context, T item, DeckLook look)
  cardBuilder;

  /// The card read as one sentence (spec 005 FR-003).
  final String Function(BuildContext context, T item) sentence;

  /// A last card after the items, given Back to today when it is input.
  final Widget Function({VoidCallback? onBackToToday})? ending;

  /// Wraps the front card only, so a hero tag is never shared.
  final Widget Function(T item, Widget card)? heroBuilder;

  final ValueChanged<T>? onOpen;

  /// The hold menu's actions for the screen reader, by label.
  final Map<String, VoidCallback> Function(T item)? semanticActions;

  /// Wraps an input page in the hold menu; [page] draws it lifted or not.
  final Widget Function(
    BuildContext context,
    T item,
    Widget Function({required bool lifted}) page,
  )?
  menuBuilder;

  /// From 0 to 1, the deck coming back as a riffle's last two pages: the
  /// card behind the front turns in, then the deck over it (D65, D122).
  final Animation<double>? turningIn;

  @override
  State<Deck<T>> createState() => DeckState<T>();
}

class DeckState<T> extends State<Deck<T>> with TickerProviderStateMixin {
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

  int get _lastIndex =>
      widget.ending == null ? widget.items.length - 1 : widget.items.length;

  bool _isEnding(int index) =>
      widget.ending != null && index == widget.items.length;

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
                    itemCount: _lastIndex + 1,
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
        if (widget.turningIn case final turningIn?) {
          stack = _turnIn(turningIn, rect, stack);
        }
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

  /// Keeps one tree shape throughout, so the deck's pages keep their place.
  Widget _turnIn(Animation<double> animation, Rect rect, Widget deck) {
    Matrix4 turned(double degrees) => Matrix4.identity()
      ..setEntry(3, 2, AppMotion.rifflePerspective)
      ..rotateY(-degrees * math.pi / 180);
    return AnimatedBuilder(
      animation: animation,
      child: deck,
      builder: (context, deck) {
        final front = _page.round();
        final behind = front < _lastIndex ? front + 1 : null;
        final timing = RiffleTiming.forCards(
          behind == null ? 1 : AppMotion.turnInPages,
        );
        final done =
            animation.value >= 1 || MediaQuery.disableAnimationsOf(context);
        final elapsed = done ? timing.total : timing.total * animation.value;
        final back = timing.angle(0, elapsed);
        final top = timing.angle(timing.dealt - 1, elapsed);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(
              rect: rect,
              child: behind == null || back >= 90 || done
                  ? const SizedBox.shrink()
                  : IgnorePointer(
                      child: ExcludeSemantics(
                        child: Transform(
                          alignment: Alignment.centerLeft,
                          transform: turned(back),
                          child: _restingCard(behind),
                        ),
                      ),
                    ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: top < 90 ? 1 : 0,
                child: Transform(
                  origin: Offset(rect.left, rect.center.dy),
                  transform: turned(math.min(top, 89)),
                  child: deck,
                ),
              ),
            ),
          ],
        );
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

  Widget _restingCard(int index) => _isEnding(index)
      ? widget.ending!()
      : widget.cardBuilder(context, widget.items[index], (
          depthMix: 0,
          pressed: false,
          focused: false,
          sideBySide: _sideBySide,
          scrollController: null,
          physics: null,
        ));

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
    final Widget card = _isEnding(index)
        ? widget.ending!()
        : _heroIfFront(
            index,
            widget.cardBuilder(context, widget.items[index], (
              depthMix: placement.depthMix,
              pressed: _pressed == index,
              focused: _focused == index,
              sideBySide: sideBySide,
              scrollController: _deckFor(index),
              physics: const NeverScrollableScrollPhysics(),
            )),
          );
    return Positioned.fromRect(
      key: ValueKey(
        _isEnding(index) ? 'ending' : widget.keyOf(widget.items[index]),
      ),
      rect: rest.shift(placement.offset),
      child: card,
    );
  }

  /// Only the front card grows into the detail, so a tag is never shared.
  Widget _heroIfFront(int index, Widget card) {
    final hero = widget.heroBuilder;
    return hero != null && index == _page.round()
        ? hero(widget.items[index], card)
        : card;
  }

  /// The invisible page: a laid-out copy of the card for hit testing and
  /// scrolling at large text, and the card's semantics (FR-003).
  Widget _inputPage(BuildContext context, int index, bool sideBySide) {
    if (_isEnding(index)) {
      return Visibility.maintain(
        visible: false,
        child: Semantics(
          container: true,
          child: widget.ending!(onBackToToday: backToToday),
        ),
      );
    }
    final strings = AppLocalizations.of(context);
    final card = widget.items[index];
    final onOpen = widget.onOpen;
    final menu = widget.menuBuilder;
    Widget look(ScrollController? scroll) => widget.cardBuilder(context, card, (
      depthMix: 0,
      pressed: false,
      focused: false,
      sideBySide: sideBySide,
      scrollController: scroll,
      physics: null,
    ));
    Widget page({required bool lifted}) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: (_) => setState(() => _pressed = index),
      onTapUp: (_) => setState(() => _pressed = null),
      onTapCancel: () => setState(() => _pressed = null),
      onTap: onOpen == null ? null : () => onOpen(card),
      child: lifted
          ? look(null)
          : Visibility.maintain(visible: false, child: look(_ghostFor(index))),
    );
    return Focus(
      onFocusChange: (focused) =>
          setState(() => _focused = focused ? index : null),
      child: Semantics(
        container: true,
        label: widget.sentence(context, card),
        onTap: onOpen == null ? null : () => onOpen(card),
        onTapHint: onOpen == null ? null : strings.cardActionOpen,
        customSemanticsActions: {
          if (index < _lastIndex)
            CustomSemanticsAction(label: strings.cardActionNext): () =>
                _goTo(index + 1),
          if (index > 0)
            CustomSemanticsAction(label: strings.cardActionPrevious): () =>
                _goTo(index - 1),
          for (final MapEntry(:key, :value)
              in (widget.semanticActions?.call(card) ?? const {}).entries)
            CustomSemanticsAction(label: key): value,
        },
        child: menu == null ? page(lifted: false) : menu(context, card, page),
      ),
    );
  }
}
