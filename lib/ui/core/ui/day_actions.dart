import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:material_ui/material_ui.dart';

/// Call and Message on a card on its day, in place of the footer's detail
/// line (spec 012 story 4.1): each at least 48pt tall, in the card's ink.
class DayActions extends StatelessWidget {
  const DayActions({
    required this.fill,
    required this.ink,
    required this.onCall,
    required this.onMessage,
    super.key,
  });

  final Color fill;
  final Color ink;
  final VoidCallback onCall;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        Expanded(
          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            child: Material(
              color: fill,
              borderRadius: const BorderRadius.all(AppRadii.tile),
              child: InkWell(
                borderRadius: const BorderRadius.all(AppRadii.tile),
                onTap: onPressed,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.minTarget,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.xs,
                    children: [
                      Icon(icon, color: ink),
                      Flexible(
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.of(context).cardMeaning
                              .copyWith(color: ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
    return Row(
      spacing: AppSpacing.s,
      children: [
        button(
          ios ? CupertinoIcons.phone_fill : Icons.call,
          strings.dayCall,
          onCall,
        ),
        button(
          ios ? CupertinoIcons.chat_bubble_fill : Icons.message,
          strings.dayMessage,
          onMessage,
        ),
      ],
    );
  }
}

/// The person to call or message: the only one, or on a shared card with
/// two numbers, the one picked in an action sheet on iOS and a simple
/// dialog elsewhere, as Add to circle asks (D100).
Future<DayPhone?> chooseDayPhone(
  BuildContext context,
  List<DayPhone> phones, {
  required bool message,
}) async {
  if (phones.length == 1) return phones.single;
  final strings = AppLocalizations.of(context);
  String label(DayPhone phone) => message
      ? strings.dayMessagePerson(phone.name)
      : strings.dayCallPerson(phone.name);
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    return showCupertinoModalPopup<DayPhone>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        actions: [
          for (final phone in phones)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(context).pop(phone),
              child: Text(label(phone)),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancelButton),
        ),
      ),
    );
  }
  return showDialog<DayPhone>(
    context: context,
    builder: (context) => SimpleDialog(
      children: [
        for (final phone in phones)
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(phone),
            child: Text(label(phone)),
          ),
      ],
    ),
  );
}
