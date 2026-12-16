import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/circles/view_models/circle_view_model.dart';
import 'package:datebook/ui/circles/widgets/add_to_circle.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_hero.dart';
import 'package:datebook/ui/core/ui/card_size.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/circle_view.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/face_folder.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Inside a circle: the lid, and its people as one overlapping stack of
/// upright cards, 76pt of each showing (story 2, D39 to D44).
class CircleScreen extends ConsumerWidget {
  const CircleScreen({required this.circleId, super.key});

  final String circleId;

  /// The pile's hold menu, as on Coming up (D110). The editor pops back
  /// to this screen, so saving returns to the pile.
  void _act(
    BuildContext context,
    WidgetRef ref,
    CardView card,
    CardAction action,
  ) {
    switch (action) {
      case CardAction.edit:
        unawaited(context.push<String>(Routes.editCard(card.occasionId)));
      case CardAction.addToCircle:
        unawaited(addToCircle(context, ref, card.occasionId));
      case CardAction.share:
        break;
      case CardAction.delete:
        final viewModel = ref.read(circleViewModelProvider(circleId).notifier);
        unawaited(
          deleteAfterConfirming(
            context,
            card,
            () => viewModel.delete(card.occasionId),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = circleViewModelProvider(circleId);
    ref.listen(provider, (_, next) {
      // Deleted elsewhere: nothing left to show.
      if (next case AsyncData(value: null)) {
        if (context.canPop()) context.pop();
      }
    });
    final state = ref.watch(provider).value;
    final theme = Theme.of(context);
    final page = theme.scaffoldBackgroundColor;
    final tint = state == null
        ? page
        : Color.lerp(
            page,
            CardPalette.of(state.circle.color).fill(theme.brightness),
            AppDepth.pageTint,
          )!;
    void back() => unawaited(Navigator.of(context).maybePop());

    final route = ModalRoute.of(context)?.animation;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (route == null || MediaQuery.disableAnimationsOf(context))
            ColoredBox(color: tint)
          else
            FadeTransition(
              opacity: route,
              child: ColoredBox(color: tint),
            ),
          SafeArea(
            child: state == null
                ? const SizedBox.expand()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.m,
                          AppSpacing.s,
                          AppSpacing.m,
                          AppSpacing.m,
                        ),
                        child: CircleHero(
                          circleId: circleId,
                          child: Lid(
                            circle: state.circle,
                            onBack: back,
                            onAdd: () => unawaited(
                              context.push<String>(Routes.editCircle(circleId)),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        // The people come out from under the lid's edge.
                        child: ClipRect(
                          child: _Pile(
                            cards: state.cards,
                            onOpen: (occasionId) => unawaited(
                              context.push(Routes.card(occasionId)),
                            ),
                            onAction: (card, action) =>
                                _act(context, ref, card, action),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// The circle card flying into the lid and back (D39). Follows the back
/// swipe, so the lid never leaves the screen.
class CircleHero extends StatelessWidget {
  const CircleHero({required this.circleId, required this.child, super.key});

  final String circleId;
  final Widget child;

  @override
  Widget build(BuildContext context) => Hero(
    tag: ('circle', circleId),
    curve: AppMotion.expandCurve,
    transitionOnUserGestures: true,
    createRectTween: (begin, end) => RectTween(begin: begin, end: end),
    flightShuttleBuilder: (context, animation, direction, from, to) {
      final opening = direction == HeroFlightDirection.push;
      final cardContext = opening ? from : to;
      final card = cardContext.widget;
      final lid = opening ? to.widget : from.widget;
      // The card fades into the lid as it shrinks, and back.
      final toLid = opening ? animation : ReverseAnimation(animation);
      return Material(
        type: MaterialType.transparency,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: ReverseAnimation(toLid),
              child: FittedBox(
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                child: SizedBox.fromSize(
                  size: (cardContext.findRenderObject()! as RenderBox).size,
                  child: (card as Hero).child,
                ),
              ),
            ),
            FadeTransition(opacity: toLid, child: (lid as Hero).child),
          ],
        ),
      );
    },
    child: Material(type: MaterialType.transparency, child: child),
  );
}

/// The circle card at the top of the screen: Back, its faces and name, and
/// + to change who is in it (D39, D42, D51). A tap on it goes back.
class Lid extends StatelessWidget {
  const Lid({
    required this.circle,
    required this.onBack,
    required this.onAdd,
    super.key,
  });

  final CircleView circle;
  final VoidCallback onBack;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final page = theme.scaffoldBackgroundColor;
    final swatch = CardPalette.of(circle.color);
    final fill = swatch.fill(brightness);
    final ink = swatch.ink(brightness);
    final buttonFill = ink.withValues(alpha: AppColors.barFillAlpha);
    return Semantics(
      container: true,
      label: strings.circleSentence(circle.name, circle.count),
      onTap: onBack,
      onTapHint: strings.backButton,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onBack,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.lidHeight),
          child: CardSurface(
            fill: fill,
            ink: ink,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Row(
                spacing: AppSpacing.m,
                children: [
                  BarSymbolButton(
                    label: strings.backButton,
                    ios: CupertinoIcons.chevron_back,
                    android: Icons.arrow_back,
                    onPressed: onBack,
                    color: ink,
                    fill: buttonFill,
                  ),
                  FaceFolder(
                    faces: circle.faces,
                    fill: Color.lerp(fill, page, AppDepth.tile)!,
                    ink: ink,
                    size: AppSizes.lidFolder,
                  ),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            circle.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.of(context).sheetTitle
                                .copyWith(color: ink),
                          ),
                          Text(
                            strings.circleCount(circle.count),
                            style: AppText.of(context).cardDetail
                                .copyWith(color: ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                  BarSymbolButton(
                    label: strings.circleAddPeople,
                    ios: CupertinoIcons.add,
                    android: Icons.person_add_alt,
                    onPressed: onAdd,
                    color: ink,
                    fill: buttonFill,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The people, one overlapping stack: each card shows its top 76pt and the
/// last shows whole; it scrolls when taller than the screen (D40, D41).
/// They come out from under the lid 30ms apart, the first five only (D43).
class _Pile extends StatelessWidget {
  const _Pile({
    required this.cards,
    required this.onOpen,
    required this.onAction,
  });

  final List<CardView> cards;
  final ValueChanged<String> onOpen;
  final void Function(CardView card, CardAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final words = CardWords.of(context);
    final route = ModalRoute.of(context)?.animation;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final rect = cardRect(
          Size(box.maxWidth, box.maxHeight + AppSizes.pileEdge),
          behindCount: 0,
        );
        final width = rect.width;
        final height = math.min(rect.height, box.maxHeight);
        final total = AppSizes.pileEdge * (cards.length - 1) + height;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.m),
          child: Center(
            child: SizedBox(
              width: width,
              height: total,
              child: Stack(
                children: [
                  for (final (index, card) in cards.indexed)
                    Positioned(
                      top: AppSizes.pileEdge * index,
                      left: 0,
                      right: 0,
                      height: height,
                      child: _Entering(
                        animation: route,
                        index: index,
                        reduceMotion: reduceMotion,
                        child: Semantics(
                          container: true,
                          label: words.sentence(card),
                          onTap: () => onOpen(card.occasionId),
                          onTapHint: strings.cardActionOpen,
                          customSemanticsActions: {
                            for (final action in CardAction.values)
                              if (action.enabled)
                                CustomSemanticsAction(
                                  label: action.label(strings),
                                ): () =>
                                    onAction(card, action),
                          },
                          child: CardActionsMenu(
                            onSelected: (action) => onAction(card, action),
                            builder: (context, {required lifted}) =>
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  excludeFromSemantics: true,
                                  onTap: () => onOpen(card.occasionId),
                                  child: CardHero(
                                    occasionId: card.occasionId,
                                    child: DateCard(
                                      card: card,
                                      inPile: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                    ),
                                  ),
                                ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One card sliding down from under the lid as the route opens.
class _Entering extends StatelessWidget {
  const _Entering({
    required this.animation,
    required this.index,
    required this.reduceMotion,
    required this.child,
  });

  final Animation<double>? animation;
  final int index;
  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final route = animation;
    if (route == null || reduceMotion) return child;
    final total = AppMotion.expandDuration.inMicroseconds;
    final start =
        AppMotion.circleStagger.inMicroseconds *
        math.min(index, AppMotion.circleStaggered - 1) /
        total;
    final curved = CurvedAnimation(
      parent: route,
      curve: Interval(start, 1, curve: AppMotion.expandCurve),
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) => Transform.translate(
        offset: Offset(
          0,
          -(AppSizes.pileEdge * index + AppSizes.pileEdge) * (1 - curved.value),
        ),
        child: child,
      ),
      child: child,
    );
  }
}
