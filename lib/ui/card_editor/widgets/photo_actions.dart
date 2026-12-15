import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum PhotoAction { replace, remove }

/// The photo's choices: an action sheet on iOS, a bottom sheet elsewhere;
/// null when cancelled (D86, HIG Action sheets).
Future<PhotoAction?> choosePhotoAction(BuildContext context) {
  final strings = AppLocalizations.of(context);
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    return showCupertinoModalPopup<PhotoAction>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        actions: [
          // Destructive choices go at the top (HIG Action sheets).
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(PhotoAction.remove),
            child: Text(strings.removePhoto),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(context).pop(PhotoAction.replace),
            child: Text(strings.choosePhotoAgain),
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
  return showModalBottomSheet<PhotoAction>(
    context: context,
    useSafeArea: true,
    builder: (context) {
      final error = Theme.of(context).colorScheme.error;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(strings.choosePhotoAgain),
            onTap: () => Navigator.of(context).pop(PhotoAction.replace),
          ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: error),
            title: Text(strings.removePhoto, style: TextStyle(color: error)),
            onTap: () => Navigator.of(context).pop(PhotoAction.remove),
          ),
          ListTile(
            title: Text(strings.cancelButton),
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      );
    },
  );
}
