import 'dart:async';

import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/card_editor/widgets/notifications_explainer.dart';
import 'package:datebook/ui/coming_up/view_models/coming_up_view_model.dart';
import 'package:datebook/ui/coming_up/widgets/bottom_bar.dart';
import 'package:datebook/ui/coming_up/widgets/card_stack.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_size.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/empty_card.dart';
import 'package:datebook/ui/core/ui/segmented_switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every date in the next twelve months as a stack of cards (spec 005).
class ComingUpScreen extends ConsumerStatefulWidget {
  const ComingUpScreen({super.key, this.focus});

  /// The card a reminder opened the app on (story 5).
  final ComingUpFocus? focus;

  @override
  ConsumerState<ComingUpScreen> createState() => _ComingUpScreenState();
}

class _ComingUpScreenState extends ConsumerState<ComingUpScreen>
    with WidgetsBindingObserver {
  final _stack = GlobalKey<CardStackState>();
  PageController? _controller;
  var _index = 0;
  String? _frontId;
  var _hintStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ComingUpScreen old) {
    super.didUpdateWidget(old);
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

  /// iOS only: the system's scroll-to-top gesture (D66).
  @override
  void handleStatusBarTap() {
    if (ModalRoute.of(context)?.isCurrent ?? true) _backToToday();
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
    final state = ref.watch(comingUpViewModelProvider).value;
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

    final front = _index < cards.length ? cards[_index] : null;
    final tint = front == null
        ? page
        : Color.lerp(
            page,
            CardPalette.of(front.color).fill(theme.brightness),
            AppDepth.pageTint,
          )!;
    final dotIndex = _index.clamp(0, cards.isEmpty ? 0 : cards.length - 1);

    return Scaffold(
      backgroundColor: page,
      body: Listener(
        onPointerDown: (_) => _stack.currentState?.interrupt(),
        child: AnimatedContainer(
          duration: AppMotion.tint,
          color: tint,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                  child: Center(
                    child: SegmentedSwitch(
                      selected: HomeSegment.comingUp,
                      onReselect: _backToToday,
                    ),
                  ),
                ),
                Expanded(
                  child: switch (state) {
                    null => const SizedBox.expand(),
                    _ when cards.isEmpty => _EmptyStack(
                      onAdd: () =>
                          unawaited(_openEditor(Routes.newCard(), isNew: true)),
                    ),
                    final state => CardStack(
                      key: _stack,
                      cards: cards,
                      controller: _controller!,
                      onIndexChanged: (index) => _setIndex(index, state),
                      onOpen: (card) =>
                          unawaited(context.push(Routes.card(card.occasionId))),
                      onAction: _onAction,
                    ),
                  },
                ),
                BottomBar(
                  onSettings: () => unawaited(context.push(Routes.settings)),
                  onAdd: () =>
                      unawaited(_openEditor(Routes.newCard(), isNew: true)),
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
    );
  }
}

class _EmptyStack extends StatelessWidget {
  const _EmptyStack({required this.onAdd});

  final VoidCallback onAdd;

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
                line: strings.emptyLine,
                primaryLabel: strings.startEmptyCard,
                onPrimary: onAdd,
                secondaryLabel: strings.importFromContacts,
              ),
            ),
          ],
        );
      },
    );
  }
}
