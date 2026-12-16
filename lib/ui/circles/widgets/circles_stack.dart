import 'dart:async';

import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/circles/view_models/circles_view_model.dart';
import 'package:datebook/ui/circles/widgets/circle_screen.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_size.dart';
import 'package:datebook/ui/core/ui/circle_card.dart';
import 'package:datebook/ui/core/ui/circle_view.dart';
import 'package:datebook/ui/core/ui/closing_card.dart';
import 'package:datebook/ui/core/ui/confirm.dart';
import 'package:datebook/ui/core/ui/deck/deck.dart';
import 'package:datebook/ui/core/ui/empty_card.dart';
import 'package:datebook/ui/core/ui/hold_menu.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum CircleAction { edit, delete }

/// The Circles side of home: the circles as a deck, or the intro card
/// until the first one exists (stories 1.1 and 3.3, FR-003).
class CirclesStack extends ConsumerWidget {
  const CirclesStack({
    required this.circles,
    required this.controller,
    required this.onIndexChanged,
    required this.onNewCircle,
    this.onOpen,
    super.key,
  });

  final List<CircleView> circles;
  final PageController controller;
  final ValueChanged<int> onIndexChanged;
  final VoidCallback onNewCircle;
  final ValueChanged<CircleView>? onOpen;

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    CircleView circle,
    CircleAction action,
  ) async {
    switch (action) {
      case CircleAction.edit:
        await context.push<String>(Routes.editCircle(circle.id));
      case CircleAction.delete:
        final strings = AppLocalizations.of(context);
        final sure = await confirm(
          context,
          title: strings.deleteCircleTitle(circle.name),
          body: strings.deleteCircleBody,
          cancelLabel: strings.cancelButton,
          confirmLabel: strings.deleteCircle,
          destructive: true,
        );
        if (!sure || !context.mounted) return;
        final deleted = await ref
            .read(circlesViewModelProvider.notifier)
            .delete(circle.id);
        if (deleted is Err && context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(strings.deleteFailed)));
        }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    if (circles.isEmpty) {
      return LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            Positioned.fromRect(
              rect: cardRect(
                box.biggest,
                behindCount: behindCountFor(MediaQuery.sizeOf(context).height),
              ),
              child: EmptyCard(
                title: strings.circlesIntroTitle,
                line: strings.circlesIntroLine,
                primaryLabel: strings.newCircle,
                onPrimary: onNewCircle,
              ),
            ),
          ],
        ),
      );
    }
    List<HoldItem<CircleAction>> items() => [
      (
        value: CircleAction.edit,
        label: strings.editCircle,
        icon: CardAction.edit.icon,
        enabled: true,
        destructive: false,
      ),
      (
        value: CircleAction.delete,
        label: strings.deleteCircle,
        icon: CardAction.delete.icon,
        enabled: true,
        destructive: true,
      ),
    ];
    return Deck<CircleView>(
      items: circles,
      controller: controller,
      onIndexChanged: onIndexChanged,
      keyOf: (circle) => circle.id,
      cardBuilder: (context, circle, look) => CircleCard(
        circle: circle,
        depthMix: look.depthMix,
        pressed: look.pressed,
        focused: look.focused,
        onAddPeople: circle.count == 0
            ? () => unawaited(_act(context, ref, circle, CircleAction.edit))
            : null,
      ),
      sentence: (context, circle) =>
          strings.circleSentence(circle.name, circle.count),
      ending: ({onBackToToday}) => ClosingCard(
        title: strings.circlesClosingTitle,
        line: strings.circlesClosingCount(circles.length),
        backLabel: strings.backToFirstCircle,
        onBack: onBackToToday,
        secondaryLabel: strings.newCircle,
        onSecondary: onNewCircle,
      ),
      heroBuilder: (circle, card) =>
          CircleHero(circleId: circle.id, child: card),
      onOpen: onOpen,
      semanticActions: (circle) => {
        if (circle.count == 0)
          strings.circleAddPeople: () =>
              unawaited(_act(context, ref, circle, CircleAction.edit)),
        for (final item in items())
          item.label: () => unawaited(_act(context, ref, circle, item.value)),
      },
      menuBuilder: (context, circle, page) => HoldMenu<CircleAction>(
        items: items(),
        onSelected: (action) => unawaited(_act(context, ref, circle, action)),
        builder: (context, {required lifted}) => page(lifted: lifted),
      ),
    );
  }
}
