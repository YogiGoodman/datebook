import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/ids.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/name_prompt.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Add to circle (story 3.2, D51, D112, D117): the circles, the card's own
/// ones ticked. A tap adds the card's people, or takes them out of a ticked
/// one, and the list stays open for more until Done, as the editor's Circles
/// menu does. New circle last asks only for a name and stays on the card.
/// An action sheet on iOS and a dialog on Android.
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
  final repository = ref.read(circleRepositoryProvider);
  final joined = {
    for (final circle in circles)
      if (personIds.every(
        (id) => byPerson[id]?.any((c) => c.id == circle.id) ?? false,
      ))
        circle.id,
  };

  Future<void> toggle(Circle circle, StateSetter setState) async {
    final leave = joined.contains(circle.id);
    for (final id in personIds) {
      final result = leave
          ? await repository.removeFromCircle(id, circle.id)
          : await repository.addToCircle(id, circle.id);
      if (result case Err()) {
        if (context.mounted) _failed(context, strings);
        return;
      }
    }
    setState(() => leave ? joined.remove(circle.id) : joined.add(circle.id));
  }

  var makeNew = false;
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => CupertinoActionSheet(
          title: Text(strings.cardActionAddToCircle),
          actions: [
            for (final circle in circles)
              CupertinoActionSheetAction(
                onPressed: () => toggle(circle, setState),
                child: Semantics(
                  selected: joined.contains(circle.id),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.s,
                    children: [
                      Flexible(child: Text(circle.name)),
                      if (joined.contains(circle.id))
                        const Icon(CupertinoIcons.checkmark),
                    ],
                  ),
                ),
              ),
            CupertinoActionSheetAction(
              onPressed: () {
                makeNew = true;
                Navigator.of(context).pop();
              },
              child: Text(strings.newCircle),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(context).pop(),
            child: Text(strings.doneButton),
          ),
        ),
      ),
    );
  } else {
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(strings.cardActionAddToCircle),
          contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final circle in circles)
                  ListTile(
                    selected: joined.contains(circle.id),
                    title: Text(circle.name),
                    trailing: joined.contains(circle.id)
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => toggle(circle, setState),
                  ),
                ListTile(
                  leading: const Icon(Icons.add),
                  title: Text(strings.newCircle),
                  onTap: () {
                    makeNew = true;
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(strings.doneButton),
            ),
          ],
        ),
      ),
    );
  }
  if (!makeNew || !context.mounted) return;
  final name = await promptForName(
    context,
    title: strings.newCircle,
    message: strings.newCirclePrompt,
    placeholder: strings.nameField,
    cancelLabel: strings.cancelButton,
    confirmLabel: strings.createButton,
  );
  if (name == null || !context.mounted) return;
  final circle = Circle(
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
}

void _failed(BuildContext context, AppLocalizations strings) =>
    Note.of(context).show(strings.saveFailed, failed: true);
