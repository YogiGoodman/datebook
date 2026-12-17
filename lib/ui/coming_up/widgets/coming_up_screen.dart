import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/contract/device_access.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/all_dates/widgets/all_dates_view.dart';
import 'package:datebook/ui/card_editor/widgets/notifications_explainer.dart';
import 'package:datebook/ui/circles/view_models/circles_view_model.dart';
import 'package:datebook/ui/circles/widgets/add_to_circle.dart';
import 'package:datebook/ui/circles/widgets/circles_stack.dart';
import 'package:datebook/ui/coming_up/view_models/coming_up_view_model.dart';
import 'package:datebook/ui/coming_up/widgets/bottom_bar.dart';
import 'package:datebook/ui/coming_up/widgets/card_stack.dart';
import 'package:datebook/ui/coming_up/widgets/pull_to_search.dart';
import 'package:datebook/ui/coming_up/widgets/search_overlay.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_size.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/circle_card.dart';
import 'package:datebook/ui/core/ui/circle_view.dart';
import 'package:datebook/ui/core/ui/empty_card.dart';
import 'package:datebook/ui/core/ui/segmented_switch.dart';
import 'package:datebook/ui/core/ui/stack_entering.dart';
import 'package:datebook/ui/export/widgets/share_card_action.dart';
import 'package:datebook/ui/import/widgets/import_source_menu.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Home: every date in the next twelve months as a stack of cards (spec
/// 005), and the circles beside it (spec 010).
class ComingUpScreen extends ConsumerStatefulWidget {
  const ComingUpScreen({super.key, this.focus, this.imported = false});

  /// The card a reminder opened the app on (story 5).
  final ComingUpFocus? focus;

  /// Arrived from an import, which may be followed by the notifications
  /// explanation once (spec 012 story 1.3).
  final bool imported;

  @override
  ConsumerState<ComingUpScreen> createState() => _ComingUpScreenState();
}

class _ComingUpScreenState extends ConsumerState<ComingUpScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _stack = GlobalKey<CardStackState>();
  PageController? _controller;
  var _index = 0;
  String? _frontId;
  var _hintStarted = false;
  var _side = HomeSegment.comingUp;
  PageController? _circlesController;
  var _circleIndex = 0;
  String? _frontCircleId;

  /// A circle just made, to bring to the front once it shows.
  String? _madeCircleId;
  var _searching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.imported) _explainAfterImport();
  }

  void _explainAfterImport() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(explainNotificationsIfDue(context, ref));
      });

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _circlesController?.dispose();
    _switch.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ComingUpScreen old) {
    super.didUpdateWidget(old);
    if (widget.imported && widget.focus != old.focus) _explainAfterImport();
    final state = ref.read(comingUpViewModelProvider).value;
    final controller = _controller;
    if (widget.focus != old.focus && state != null && controller != null) {
      if (controller.hasClients) {
        controller.jumpToPage(state.pageFor(widget.focus));
      }
    }
  }

  void _setIndex(int index, ComingUpState state) {
    setState(() => _index = index);
    _frontId = index < state.cards.length
        ? state.cards[index].occasionId
        : null;
  }

  /// Keeps the same card in front when cards change, and the first card in
  /// front when the day turns on it (S1.3).
  void _follow(ComingUpState? before, ComingUpState after) {
    final controller = _controller;
    if (controller == null || !controller.hasClients) return;
    final dayTurned = before != null && before.today != after.today;
    final found = dayTurned && _index == 0
        ? 0
        : after.cards.indexWhere((c) => c.occasionId == _frontId);
    final target = found >= 0
        ? found
        : _index.clamp(0, after.cards.length).toInt();
    if (target != controller.page?.round()) controller.jumpToPage(target);
    _setIndex(target, after);
  }

  /// The saved card comes to the front, now or when the cards catch up;
  /// a new card may be followed by the notifications explanation.
  Future<void> _openEditor(String location, {bool isNew = false}) async {
    final saved = await context.push<String>(location);
    if (saved == null || !mounted) return;
    _frontId = saved;
    final state = ref.read(comingUpViewModelProvider).value;
    if (state != null && state.cards.any((c) => c.occasionId == saved)) {
      _follow(null, state);
    }
    if (isNew) await explainNotificationsIfDue(context, ref);
  }

  void _onAction(CardView card, CardAction action) {
    if (action == CardAction.edit) {
      unawaited(_openEditor(Routes.editCard(card.occasionId)));
    }
    if (action == CardAction.addToCircle) {
      unawaited(addToCircle(context, ref, card.occasionId));
    }
    if (action == CardAction.share) {
      unawaited(shareCardFrom(context, ref, card.occasionId));
    }
    if (action != CardAction.delete) return;
    final viewModel = ref.read(comingUpViewModelProvider.notifier);
    unawaited(
      deleteAfterConfirming(
        context,
        card,
        () => viewModel.delete(card.occasionId),
      ),
    );
  }

  void _backToToday() => _stack.currentState?.backToToday();

  void _openSearch() => setState(() => _searching = true);

  void _closeSearch() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _searching = false);
  }

  /// Moves the stack to [index] (spec 011).
  void _moveTo(int index, ComingUpState state) {
    final controller = _controller;
    if (index < 0 || controller == null || !controller.hasClients) return;
    moveDeck(context, controller, index, lastIndex: state.cards.length);
  }

  void _pick(CardView card, ComingUpState state) {
    _closeSearch();
    setState(() => _allDates = false);
    _switch.value = 1;
    _moveTo(
      state.cards.indexWhere((c) => c.occasionId == card.occasionId),
      state,
    );
  }

  /// Coming up as every date by month, in place; the stack keeps its place
  /// for when it comes back (D121).
  var _allDates = false;

  /// Plays each switch: All dates fades in as each month's open card slides
  /// into place; the stack comes back sliding down into place (D122).
  late final _switch = AnimationController(vsync: this, value: 1);

  late final _switchFade = CurvedAnimation(
    parent: _switch,
    curve: const Interval(0, AppMotion.switchFadePart, curve: AppMotion.enter),
  );

  void _toggleAllDates() {
    setState(() => _allDates = !_allDates);
    _switch
      ..duration = MediaQuery.disableAnimationsOf(context)
          ? AppMotion.circleFade
          : AppMotion.expandDuration
      ..forward(from: 0);
  }

  void _setCircleIndex(int index, List<CircleView> circles) {
    setState(() => _circleIndex = index);
    _frontCircleId = index < circles.length ? circles[index].id : null;
  }

  /// Keeps the same circle in front as circles come and go, once the deck
  /// has them, so a new last circle isn't clamped away.
  void _followCircles(List<CircleView> circles) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _followCirclesNow(circles);
      });

  void _followCirclesNow(List<CircleView> circles) {
    final controller = _circlesController;
    if (controller == null || !controller.hasClients || circles.isEmpty) {
      return;
    }
    final made = circles.indexWhere((c) => c.id == _madeCircleId);
    if (made >= 0) _madeCircleId = null;
    final found = made >= 0
        ? made
        : circles.indexWhere((c) => c.id == _frontCircleId);
    final target = found >= 0
        ? found
        : _circleIndex.clamp(0, circles.length - 1).toInt();
    if (target != controller.page?.round()) controller.jumpToPage(target);
    _setCircleIndex(target, circles);
  }

  /// A new circle comes to the front once it shows.
  /// The card's circle, or the one picked when it has more (D109).
  Future<void> _openCircle(CardView card) async {
    final strings = AppLocalizations.of(context);
    final marks = card.circles;
    final String? id;
    if (marks.length == 1) {
      id = marks.single.id;
    } else if (Theme.of(context).platform == TargetPlatform.iOS) {
      id = await showCupertinoModalPopup<String>(
        context: context,
        builder: (context) => CupertinoActionSheet(
          title: Text(strings.openCircle),
          actions: [
            for (final mark in marks)
              CupertinoActionSheetAction(
                onPressed: () => Navigator.of(context).pop(mark.id),
                child: Text(mark.name),
              ),
          ],
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(context).pop(),
            child: Text(strings.cancelButton),
          ),
        ),
      );
    } else {
      id = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(strings.openCircle),
          children: [
            for (final mark in marks)
              SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(mark.id),
                child: Text(mark.name),
              ),
          ],
        ),
      );
    }
    if (id != null && mounted) await context.push(Routes.circle(id));
  }

  Future<void> _newCircle() async {
    final created = await context.push<String>(Routes.newCircle());
    if (created == null || !mounted) return;
    _madeCircleId = created;
    final circles = ref.read(circlesViewModelProvider).value;
    if (circles != null) _followCircles(circles);
  }

  void _choose(HomeSegment side) => setState(() => _side = side);

  /// iOS only: the system's scroll-to-top gesture (D66).
  @override
  void handleStatusBarTap() {
    if ((ModalRoute.of(context)?.isCurrent ?? true) &&
        _side == HomeSegment.comingUp) {
      _backToToday();
    }
  }

  Future<void> _maybeNudge(ComingUpState state) async {
    if (_hintStarted || !state.hintPending || state.cards.length < 2) return;
    _hintStarted = true;
    final viewModel = ref.read(comingUpViewModelProvider.notifier);
    final controller = _controller;
    if (!MediaQuery.disableAnimationsOf(context) &&
        controller != null &&
        controller.hasClients) {
      final rest = controller.position.pixels;
      await controller.animateTo(
        rest + AppSizes.hintNudge,
        duration: AppMotion.returnDuration,
        curve: AppMotion.returnCurve,
      );
      await controller.animateTo(
        rest,
        duration: AppMotion.settleDuration,
        curve: AppMotion.settleCurve,
      );
    }
    await viewModel.markHintSeen();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(comingUpViewModelProvider, (before, after) {
      if (after.value case final state?) _follow(before?.value, state);
    });
    ref.listen(circlesViewModelProvider, (_, after) {
      if (after.value case final circles?) _followCircles(circles);
    });
    final state = ref.watch(comingUpViewModelProvider).value;
    final circles = ref.watch(circlesViewModelProvider).value;
    final theme = Theme.of(context);
    final page = theme.scaffoldBackgroundColor;
    final cards = state?.cards ?? const [];

    if (state != null && cards.isNotEmpty && _controller == null) {
      _index = state.pageFor(widget.focus);
      _frontId = cards[_index].occasionId;
      _controller = PageController(initialPage: _index);
    }
    if (state != null && cards.length >= 2 && !_hintStarted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_maybeNudge(state));
      });
    }

    final shownCircles = circles ?? const <CircleView>[];
    if (shownCircles.isNotEmpty && _circlesController == null) {
      _frontCircleId ??= shownCircles.first.id;
      _circleIndex = shownCircles
          .indexWhere((c) => c.id == _frontCircleId)
          .clamp(0, shownCircles.length - 1);
      _circlesController = PageController(initialPage: _circleIndex);
    }
    final onCircles = _side == HomeSegment.circles;
    final frontColor = onCircles
        ? (_circleIndex < shownCircles.length
              ? shownCircles[_circleIndex].color
              : null)
        : (_index < cards.length && !_allDates ? cards[_index].color : null);
    final tint = frontColor == null
        ? page
        : Color.lerp(
            page,
            CardPalette.of(frontColor).fill(theme.brightness),
            AppDepth.pageTint,
          )!;
    final dotIndex = _index.clamp(0, cards.isEmpty ? 0 : cards.length - 1);
    final circleDot = _circleIndex.clamp(
      0,
      shownCircles.isEmpty ? 0 : shownCircles.length - 1,
    );
    final strings = AppLocalizations.of(context);
    void newCard() => unawaited(_openEditor(Routes.newCard(), isNew: true));

    final Widget comingUp = switch (state) {
      null => const SizedBox.expand(),
      _ when cards.isEmpty => _EmptyStack(
        onAdd: newCard,
        onImport: () => unawaited(importContacts(context, ref)),
        contactsOff:
            ref.watch(contactsAccessProvider).value == DeviceAccess.declined,
      ),
      final state => Stack(
        fit: StackFit.expand,
        children: [
          // Kept built while hidden, so the stack comes back where it was.
          Offstage(
            offstage: _allDates,
            child: ExcludeFocus(
              excluding: _allDates,
              child: TickerMode(
                enabled: !_allDates,
                child: FadeTransition(
                  opacity: _switchFade,
                  child: StackEntering(
                    animation: _allDates ? null : _switch,
                    index: 0,
                    peeks: 1,
                    child: PullToSearch(
                      onPull: _openSearch,
                      child: CardStack(
                        key: _stack,
                        cards: cards,
                        controller: _controller!,
                        onIndexChanged: (index) => _setIndex(index, state),
                        onOpen: (card) => unawaited(
                          context.push(Routes.card(card.occasionId)),
                        ),
                        onAction: _onAction,
                        onCircle: (card) => unawaited(_openCircle(card)),
                        phones: state.phones,
                        onDayAction: (phone, {required message}) {
                          final service = ref.read(phoneServiceProvider);
                          unawaited(
                            message
                                ? service.message(phone.number)
                                : service.call(phone.number),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_allDates)
            FadeTransition(
              opacity: _switchFade,
              child: AllDatesView(entering: _switch),
            ),
        ],
      ),
    };
    final Widget circleSide = circles == null
        ? const SizedBox.expand()
        : CirclesStack(
            circles: shownCircles,
            controller: _circlesController ??= PageController(),
            onIndexChanged: (index) => _setCircleIndex(index, shownCircles),
            onNewCircle: () => unawaited(_newCircle()),
            onOpen: (circle) =>
                unawaited(context.push(Routes.circle(circle.id))),
          );

    return Scaffold(
      backgroundColor: page,
      // Search sits above the keyboard itself; the stack behind stays put.
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Listener(
            onPointerDown: (_) => _stack.currentState?.interrupt(),
            child: AnimatedContainer(
              duration: AppMotion.tint,
              color: tint,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s,
                      ),
                      child: Center(
                        child: SegmentedSwitch(
                          selected: _side,
                          onSelected: _choose,
                          onReselect: onCircles ? null : _backToToday,
                        ),
                      ),
                    ),
                    Expanded(
                      // Two peers, so they cross-fade rather than slide; both
                      // stay built so each keeps its place.
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _Side(shown: !onCircles, child: comingUp),
                          _Side(shown: onCircles, child: circleSide),
                        ],
                      ),
                    ),
                    if (onCircles)
                      BottomBar(
                        onSettings: () =>
                            unawaited(context.push(Routes.settings)),
                        addChoices: [
                          (
                            label: strings.newCardTitle,
                            icon: Icons.add,
                            onPressed: newCard,
                          ),
                          (
                            label: strings.newCircle,
                            icon: circleIcon.android,
                            onPressed: () => unawaited(_newCircle()),
                          ),
                        ],
                        count: shownCircles.length,
                        index: circleDot,
                        onPrevious: () => moveDeck(
                          context,
                          _circlesController!,
                          _circleIndex - 1,
                          lastIndex: shownCircles.length - 1,
                        ),
                        onNext: () => moveDeck(
                          context,
                          _circlesController!,
                          _circleIndex + 1,
                          lastIndex: shownCircles.length - 1,
                        ),
                      )
                    else
                      BottomBar(
                        onSettings: () =>
                            unawaited(context.push(Routes.settings)),
                        onAdd: newCard,
                        onSearch: cards.isEmpty ? null : _openSearch,
                        onAllDates: cards.isEmpty ? null : _toggleAllDates,
                        allDates: _allDates && cards.isNotEmpty,
                        count: cards.length,
                        index: dotIndex,
                        onPrevious: () => moveDeck(
                          context,
                          _controller!,
                          _index - 1,
                          lastIndex: cards.length,
                        ),
                        onNext: () => moveDeck(
                          context,
                          _controller!,
                          _index + 1,
                          lastIndex: cards.length,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (_searching && state != null)
            SearchOverlay(
              onClose: _closeSearch,
              onPick: (card) => _pick(card, state),
              onAdd: (name) {
                _closeSearch();
                unawaited(_openEditor(Routes.newCard(name: name), isNew: true));
              },
            ),
        ],
      ),
    );
  }
}

/// One side of home, faded out and inert while the other is shown.
class _Side extends StatelessWidget {
  const _Side({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !shown,
    child: ExcludeSemantics(
      excluding: !shown,
      child: ExcludeFocus(
        excluding: !shown,
        child: AnimatedOpacity(
          opacity: shown ? 1 : 0,
          duration: AppMotion.segmentFade,
          child: TickerMode(enabled: shown, child: child),
        ),
      ),
    ),
  );
}

class _EmptyStack extends StatelessWidget {
  const _EmptyStack({
    required this.onAdd,
    required this.onImport,
    required this.contactsOff,
  });

  final VoidCallback onAdd;
  final VoidCallback onImport;

  /// Once Contacts is declined, the welcome offers a first card and says
  /// where to turn Contacts on (spec 008 story 2.2).
  final bool contactsOff;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final rect = cardRect(
          box.biggest,
          behindCount: behindCountFor(MediaQuery.sizeOf(context).height),
        );
        return Stack(
          children: [
            Positioned.fromRect(
              rect: rect,
              child: EmptyCard(
                title: strings.welcomeTitle,
                line: contactsOff
                    ? strings.welcomeContactsOff
                    : strings.emptyLine,
                primaryLabel: contactsOff
                    ? strings.welcomeAddFirst
                    : strings.startEmptyCard,
                onPrimary: onAdd,
                secondaryLabel: contactsOff ? null : strings.importFromContacts,
                onSecondary: contactsOff ? null : onImport,
              ),
            ),
          ],
        );
      },
    );
  }
}
