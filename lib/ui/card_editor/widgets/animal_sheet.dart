import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/models/animal_face.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/pick_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The animal faces in a sheet with ✕ and a title; the one tapped, or null
/// when closed without a choice (spec 020 story 1, D132).
Future<AnimalFace?> chooseAnimalFace(
  BuildContext context,
  List<AnimalFace> faces,
) => showModalBottomSheet<AnimalFace>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (context) => AnimalSheet(faces: faces),
);

class AnimalSheet extends StatelessWidget {
  const AnimalSheet({required this.faces, super.key});

  final List<AnimalFace> faces;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    // Decoded at the size shown, not the bundled 3x size (FR-007).
    final decode =
        (AppSizes.animalFace * MediaQuery.devicePixelRatioOf(context)).round();
    return CupertinoUserInterfaceLevel(
      data: CupertinoUserInterfaceLevelData.elevated,
      child: Builder(
        builder: (context) => Material(
          color: FormColors.sheet(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.s),
              PickTopBar(
                title: strings.animalSheetTitle,
                selectLabel: null,
                onSelect: () {},
              ),
              Flexible(
                child: GridView.extent(
                  shrinkWrap: true,
                  maxCrossAxisExtent: AppSizes.animalTile,
                  padding: const EdgeInsets.all(AppSpacing.m),
                  mainAxisSpacing: AppSpacing.m,
                  crossAxisSpacing: AppSpacing.m,
                  children: [
                    for (final face in faces)
                      _FaceButton(
                        face: face,
                        label: strings.animalFace(face.name),
                        decode: decode,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaceButton extends StatelessWidget {
  const _FaceButton({
    required this.face,
    required this.label,
    required this.decode,
  });

  final AnimalFace face;
  final String label;
  final int decode;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Center(
      child: SizedBox.square(
        dimension: AppSizes.animalFace,
        child: Material(
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: Ink.image(
            image: ResizeImage(
              AssetImage(face.asset),
              width: decode,
              height: decode,
            ),
            fit: BoxFit.cover,
            child: InkWell(
              onTap: () {
                unawaited(AppHaptics.selection());
                Navigator.of(context).pop(face);
              },
            ),
          ),
        ),
      ),
    ),
  );
}
