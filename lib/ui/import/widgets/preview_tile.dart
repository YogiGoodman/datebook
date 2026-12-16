import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:material_ui/material_ui.dart';

/// One card in the import preview: its colour, face, names, what it is and
/// when, with a tick in the corner (spec 012, journey 1).
class PreviewTile extends StatelessWidget {
  const PreviewTile({
    required this.names,
    required this.initials,
    required this.meaning,
    required this.date,
    required this.color,
    required this.ticked,
    required this.onToggle,
    this.note,
    super.key,
  });

  final String names;
  final String initials;
  final String meaning;
  final String date;
  final CardSwatch color;
  final bool ticked;
  final VoidCallback onToggle;

  /// "Already in Datebook" or "Updates a card".
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final ios = theme.platform == TargetPlatform.iOS;
    final ink = color.ink(brightness);
    final secondary = ink.withValues(alpha: AppColors.secondaryInkAlpha);
    final small = theme.textTheme.bodySmall?.copyWith(color: secondary);
    return Semantics(
      button: true,
      checked: ticked,
      label: [names, meaning, date, ?note].join(', '),
      excludeSemantics: true,
      onTap: onToggle,
      child: Material(
        color: color.fill(brightness),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(AppRadii.tile),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FaceSphere(
                      initials: initials,
                      colors: color.sphere(brightness),
                      size: AppSizes.previewSphere,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      names,
                      maxLines: AppSizes.nameLines,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(color: ink),
                    ),
                    Text(
                      meaning,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small,
                    ),
                    Text(
                      date,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small,
                    ),
                    if (note != null)
                      Text(
                        note!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                  ],
                ),
                PositionedDirectional(
                  top: 0,
                  end: 0,
                  child: Icon(
                    switch ((ios, ticked)) {
                      (true, true) => CupertinoIcons.checkmark_circle_fill,
                      (true, false) => CupertinoIcons.circle,
                      (false, true) => Icons.check_circle,
                      (false, false) => Icons.radio_button_unchecked,
                    },
                    color: ink,
                    size: AppSizes.pickerTick,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
