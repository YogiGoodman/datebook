import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';

/// iOS's wheels in a popup from the bottom with Done, which answers
/// [chosen]; dismissing it answers null.
Future<T?> showWheelPopup<T>(
  BuildContext context, {
  required Widget wheels,
  required T Function() chosen,
}) => showCupertinoModalPopup<T>(
  context: context,
  builder: (context) => Container(
    height: AppSizes.pickerHeight,
    color: CupertinoColors.systemBackground.resolveFrom(context),
    child: SafeArea(
      top: false,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: CupertinoButton(
              onPressed: () => Navigator.of(context).pop(chosen()),
              child: Text(AppLocalizations.of(context).doneButton),
            ),
          ),
          Expanded(child: wheels),
        ],
      ),
    ),
  ),
);
