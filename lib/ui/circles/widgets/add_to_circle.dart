import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Add to circle (story 3.2, D51): the circles to pick from, the card's
/// own ones ticked and dimmed, and New circle last, which opens New circle
/// with the card's people ticked. An action sheet on iOS, whose context
/// menu has no submenus here, and a simple dialog on Android.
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
              onPressed: joined(circle)
                  ? () {}
                  : () => Navigator.of(context).pop(circle),
              child: Semantics(
                selected: joined(circle),
                enabled: !joined(circle),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.s,
                  children: [
                    Flexible(
                      child: Text(
                        circle.name,
                        style: joined(circle)
                            ? TextStyle(
                                color: CupertinoColors.secondaryLabel
                                    .resolveFrom(context),
                              )
                            : null,
                      ),
                    ),
                    if (joined(circle))
                      Icon(
                        CupertinoIcons.checkmark,
                        color: CupertinoColors.secondaryLabel.resolveFrom(
                          context,
                        ),
                      ),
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
              enabled: !joined(circle),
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
  if (identical(picked, newCircle)) {
    unawaited(context.push<String>(Routes.newCircle(personIds: personIds)));
    return;
  }
  final circle = picked as Circle;
  final repository = ref.read(circleRepositoryProvider);
  for (final id in personIds) {
    if (await repository.addToCircle(id, circle.id) case Err()) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.saveFailed)));
      return;
    }
  }
}
