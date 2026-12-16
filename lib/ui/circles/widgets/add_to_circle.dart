import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/ids.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/name_prompt.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Add to circle (story 3.2, D51, D112): the circles, the card's own ones
/// ticked; a tap adds the card's people, or takes them out of a ticked one.
/// New circle last asks only for a name and stays on the card. An action
/// sheet on iOS, whose context menu has no submenus here, and a simple
/// dialog on Android.
Future<void> addToCircle(
  BuildContext context,
  WidgetRef ref,
  String occasionId,
) async {
  final strings = AppLocalizations.of(context);
  final cards = await ref.read(cardsProvider.future);
  final card = cards.where((c) => c.occasion.id == occasionId).firstOrNull;
  if (card == null || !context.mounted) return;
  final personIds = [for (final person in card.people) person.id];
  final circles = await ref.read(circlesProvider.future);
  final byPerson = await ref.read(circlesByPersonProvider.future);
  if (!context.mounted) return;
  bool joined(Circle circle) => personIds.every(
    (id) => byPerson[id]?.any((c) => c.id == circle.id) ?? false,
  );

  const newCircle = Object();
  final Object? picked;
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    picked = await showCupertinoModalPopup<Object>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(strings.cardActionAddToCircle),
        actions: [
          for (final circle in circles)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(context).pop(circle),
              child: Semantics(
                selected: joined(circle),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.s,
                  children: [
                    Flexible(child: Text(circle.name)),
                    if (joined(circle)) const Icon(CupertinoIcons.checkmark),
                  ],
                ),
              ),
            ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(context).pop(newCircle),
            child: Text(strings.newCircle),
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
    picked = await showDialog<Object>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(strings.cardActionAddToCircle),
        children: [
          for (final circle in circles)
            ListTile(
              selected: joined(circle),
              title: Text(circle.name),
              trailing: joined(circle) ? const Icon(Icons.check) : null,
              onTap: () => Navigator.of(context).pop(circle),
            ),
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(strings.newCircle),
            onTap: () => Navigator.of(context).pop(newCircle),
          ),
        ],
      ),
    );
  }
  if (!context.mounted || picked == null) return;
  final repository = ref.read(circleRepositoryProvider);
  final Circle circle;
  if (identical(picked, newCircle)) {
    final name = await promptForName(
      context,
      title: strings.newCircle,
      message: strings.newCirclePrompt,
      placeholder: strings.nameField,
      cancelLabel: strings.cancelButton,
      confirmLabel: strings.createButton,
    );
    if (name == null || !context.mounted) return;
    circle = Circle(
      id: newId(),
      name: name,
      color: leastUsedColor(circles.map((c) => c.color)),
      position: circles.isEmpty
          ? 0
          : circles.map((c) => c.position).reduce(math.max) + 1,
    );
    if (await repository.createCircle(circle, personIds) case Err()) {
      if (context.mounted) _failed(context, strings);
    }
    return;
  }
  circle = picked as Circle;
  final leave = joined(circle);
  for (final id in personIds) {
    final result = leave
        ? await repository.removeFromCircle(id, circle.id)
        : await repository.addToCircle(id, circle.id);
    if (result case Err()) {
      if (context.mounted) _failed(context, strings);
      return;
    }
  }
}

void _failed(BuildContext context, AppLocalizations strings) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(strings.saveFailed)));
