import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/confirm.dart';
import 'package:datebook/ui/core/ui/hold_menu.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:material_ui/material_ui.dart';

/// The hold menu's actions, in menu order; Delete is last (D62).
enum CardAction { edit, addToCircle, share, delete }

/// Actions whose screens exist (spec 006 FR-004); all of them since Share.
const enabledCardActions = {
  CardAction.edit,
  CardAction.addToCircle,
  CardAction.share,
  CardAction.delete,
};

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

/// The card's hold menu: Edit, Add to circle, Share and Delete (D62).
class CardActionsMenu extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return HoldMenu<CardAction>(
      items: [
        for (final action in CardAction.values)
          (
            value: action,
            label: action.label(strings),
            icon: action.icon,
            enabled: action.enabled,
            destructive: action == CardAction.delete,
          ),
      ],
      onSelected: onSelected,
      builder: builder,
    );
  }
}

/// The same four actions in the opened card (story 2.2).
class CardActionsRow extends StatelessWidget {
  const CardActionsRow({
    required this.onSelected,
    required this.ink,
    this.actions = CardAction.values,
    super.key,
  });

  final ValueChanged<CardAction> onSelected;
  final Color ink;
  final List<CardAction> actions;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final action in actions)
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
Future<bool> confirmDelete(BuildContext context, CardView card) {
  final strings = AppLocalizations.of(context);
  return confirm(
    context,
    title: CardWords.of(context).deleteTitle(card),
    body: strings.deleteCardBody,
    cancelLabel: strings.cancelButton,
    confirmLabel: strings.cardActionDelete,
    destructive: true,
  );
}

/// Confirms, then runs [delete], and says briefly how it went.
Future<void> deleteAfterConfirming(
  BuildContext context,
  CardView card,
  Future<bool> Function() delete,
) async {
  if (!await confirmDelete(context, card) || !context.mounted) return;
  final strings = AppLocalizations.of(context);
  final note = Note.of(context);
  final deleted = await delete();
  note.show(
    deleted ? strings.cardDeleted : strings.deleteFailed,
    failed: !deleted,
  );
}
