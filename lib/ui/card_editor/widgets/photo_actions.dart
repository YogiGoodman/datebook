import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum PhotoAction { photo, animal, remove }

/// The photo's choices: an action sheet on iOS, a bottom sheet elsewhere;
/// null when cancelled (D86, D132, HIG Action sheets). Choose an animal
/// shows only when [animals] is true; Remove photo only with [hasPhoto].
Future<PhotoAction?> choosePhotoAction(
  BuildContext context, {
  required bool hasPhoto,
  required bool animals,
}) {
  final strings = AppLocalizations.of(context);
  final photo = hasPhoto ? strings.choosePhotoAgain : strings.choosePhoto;
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    return showCupertinoModalPopup<PhotoAction>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        actions: [
          // Destructive choices go at the top (HIG Action sheets).
          if (hasPhoto)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.of(context).pop(PhotoAction.remove),
              child: Text(strings.removePhoto),
            ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(context).pop(PhotoAction.photo),
            child: Text(photo),
          ),
          if (animals)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(context).pop(PhotoAction.animal),
              child: Text(strings.chooseAnimal),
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
            title: Text(photo),
            onTap: () => Navigator.of(context).pop(PhotoAction.photo),
          ),
          if (animals)
            ListTile(
              leading: const Icon(Icons.pets_outlined),
              title: Text(strings.chooseAnimal),
              onTap: () => Navigator.of(context).pop(PhotoAction.animal),
            ),
          if (hasPhoto)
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
