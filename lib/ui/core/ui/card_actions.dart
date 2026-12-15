import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:material_ui/material_ui.dart';

/// The hold menu's actions, in menu order; Delete is last (D62).
enum CardAction { edit, addToCircle, share, delete }

/// Actions whose screens exist; the rest are drawn disabled until specs
/// 007, 010 and 013 (spec 006 FR-004).
const enabledCardActions = {CardAction.delete};

extension CardActionWords on CardAction {
  String label(AppLocalizations strings) => switch (this) {
    CardAction.edit => strings.cardActionEdit,
    CardAction.addToCircle => strings.cardActionAddToCircle,
    CardAction.share => strings.cardActionShare,
    CardAction.delete => strings.cardActionDelete,
  };

  IconData get icon => switch (this) {
    CardAction.edit => Icons.edit_outlined,
    CardAction.addToCircle => Icons.group_add_outlined,
    CardAction.share => Icons.adaptive.share,
    CardAction.delete => Icons.delete_outline,
  };

  bool get enabled => enabledCardActions.contains(this);
}

/// Wraps a card so a long press shows the platform's hold menu: the system
/// context menu on iOS, a Material menu at the finger elsewhere.
class CardActionsMenu extends StatefulWidget {
  const CardActionsMenu({
    required this.onSelected,
    required this.builder,
    super.key,
  });

  final ValueChanged<CardAction> onSelected;

  /// [lifted] is true while the iOS preview is up, so an invisible page can
  /// draw its card for the preview.
  final Widget Function(BuildContext context, {required bool lifted}) builder;

  @override
  State<CardActionsMenu> createState() => _CardActionsMenuState();
}

class _CardActionsMenuState extends State<CardActionsMenu> {
  final _menu = MenuController();
  Size? _restSize;

  /// Acts once the menu has fully closed, so a confirmation never opens
  /// over the closing menu.
  void _choose(BuildContext menuContext, CardAction action) {
    final menu = ModalRoute.of(menuContext);
    Navigator.of(menuContext).pop();
    unawaited(
      (menu?.completed ?? Future<void>.value()).then((_) {
        if (mounted) widget.onSelected(action);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (theme.platform == TargetPlatform.iOS) {
      final menu = CupertinoContextMenu.builder(
        actions: [
          for (final action in CardAction.values)
            Builder(
              builder: (menuContext) => CupertinoContextMenuAction(
                isDestructiveAction: action == CardAction.delete,
                trailingIcon: action.icon,
                onPressed: action.enabled
                    ? () => _choose(menuContext, action)
                    : null,
                child: Semantics(
                  enabled: action.enabled,
                  child: Text(
                    action.label(strings),
                    style: action.enabled
                        ? null
                        : TextStyle(color: theme.disabledColor),
                  ),
                ),
              ),
            ),
        ],
        builder: (context, animation) => AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final child = widget.builder(context, lifted: animation.value > 0);
            final rest = _restSize;
            if (animation.value < CupertinoContextMenu.animationOpensAt ||
                rest == null) {
              return child;
            }
            // A full card leaves the menu no room, so the open preview is
            // scaled down to fit.
            final most =
                MediaQuery.sizeOf(context).height *
                AppSizes.menuPreviewFraction;
            final scale = (most / rest.height).clamp(0.0, 1.0);
            return SizedBox.fromSize(
              size: rest * scale,
              child: FittedBox(
                child: SizedBox.fromSize(size: rest, child: child),
              ),
            );
          },
        ),
      );
      return LayoutBuilder(
        builder: (context, box) {
          _restSize = box.biggest.isFinite ? box.biggest : null;
          return menu;
        },
      );
    }
    return MenuAnchor(
      controller: _menu,
      menuChildren: [
        for (final action in CardAction.values)
          MenuItemButton(
            leadingIcon: Icon(action.icon),
            style: action == CardAction.delete
                ? MenuItemButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    iconColor: theme.colorScheme.error,
                  )
                : null,
            onPressed: action.enabled ? () => widget.onSelected(action) : null,
            child: Text(action.label(strings)),
          ),
      ],
      child: GestureDetector(
        excludeFromSemantics: true,
        onLongPressStart: (details) {
          unawaited(Feedback.forLongPress(context));
          _menu.open(position: details.localPosition);
        },
        child: widget.builder(context, lifted: false),
      ),
    );
  }
}

/// The same four actions in the opened card (story 2.2).
class CardActionsRow extends StatelessWidget {
  const CardActionsRow({
    required this.onSelected,
    required this.ink,
    super.key,
  });

  final ValueChanged<CardAction> onSelected;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final action in CardAction.values)
          IconButton(
            tooltip: action.label(strings),
            color: action == CardAction.delete ? error : ink,
            onPressed: action.enabled ? () => onSelected(action) : null,
            icon: Icon(action.icon),
          ),
      ],
    );
  }
}

/// True when the person confirmed; nothing is deleted otherwise (C3).
Future<bool> confirmDelete(BuildContext context, CardView card) async {
  final strings = AppLocalizations.of(context);
  final title = Text(CardWords.of(context).deleteTitle(card));
  final body = Text(strings.deleteCardBody);
  final bool? confirmed;
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: title,
        content: body,
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancelButton),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.cardActionDelete),
          ),
        ],
      ),
    );
  } else {
    confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: title,
        content: body,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(strings.cardActionDelete),
          ),
        ],
      ),
    );
  }
  return confirmed ?? false;
}

/// Confirms, then runs [delete]; says so briefly if it failed.
Future<void> deleteAfterConfirming(
  BuildContext context,
  CardView card,
  Future<bool> Function() delete,
) async {
  if (!await confirmDelete(context, card)) return;
  if (await delete() || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context).deleteFailed)),
  );
}
