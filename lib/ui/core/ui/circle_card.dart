import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/circle_view.dart';
import 'package:datebook/ui/core/ui/face_folder.dart';
import 'package:datebook/ui/core/ui/fitted_name.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/name_room.dart';
import 'package:material_ui/material_ui.dart';

/// A circle's icon wherever circles show: a group of people.
const RowIcon circleIcon = (
  ios: CupertinoIcons.person_3,
  android: Icons.group_outlined,
);

/// The circle card: the group icon and "Circle · N people", a folder of
/// faces where a person card has its sphere, and the name (FR-001, D60).
/// Semantics live on the deck's page, so the card itself is excluded.
class CircleCard extends StatelessWidget {
  const CircleCard({
    required this.circle,
    this.depthMix = 0,
    this.pressed = false,
    this.focused = false,
    super.key,
  });

  final CircleView circle;

  /// 0 is the circle's own colour, 1 the page colour (D55, D80).
  final double depthMix;
  final bool pressed;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final page = theme.scaffoldBackgroundColor;
    final swatch = CardPalette.of(circle.color);
    final fill = Color.lerp(swatch.fill(brightness), page, depthMix)!;
    final ink = swatch.ink(brightness);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final folderSize = (AppSizes.sphere / textScale).clamp(
      AppSizes.sphereMin,
      AppSizes.sphere,
    );
    final detail = AppText.of(context).cardDetail.copyWith(color: ink);
    final header = Row(
      children: [
        Icon(
          switch (theme.platform) {
            TargetPlatform.iOS || TargetPlatform.macOS => circleIcon.ios,
            _ => circleIcon.android,
          },
          color: ink,
          size: AppSizes.rowIcon,
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(child: Text(strings.circleCount(circle.count), style: detail)),
      ],
    );
    final nameStyle = DefaultTextStyle.of(context).style
        .merge(AppText.of(context).cardName)
        .copyWith(color: ink);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    return ExcludeSemantics(
      child: CardSurface(
        fill: fill,
        ink: ink,
        pressed: pressed,
        focused: focused,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth - 2 * AppSpacing.l;
            final fitted = nameStyle.copyWith(
              fontSize: fittedSize(
                circle.name,
                nameStyle,
                width,
                scaler,
                direction,
              ),
            );
            return SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.l),
              child: NameRoom(
                height: (box.maxHeight - 2 * AppSpacing.l).clamp(
                  0,
                  double.infinity,
                ),
                sphereMax: folderSize,
                sphereMin: AppSizes.sphereMin,
                nameMinHeight:
                    AppSizes.nameLines * lineHeight(fitted, scaler, direction),
                gaps: (AppSpacing.m, AppSpacing.m, AppSpacing.l),
                top: header,
                sphere: (size) => Center(
                  child: FaceFolder(
                    faces: circle.faces,
                    fill: Color.lerp(fill, page, AppDepth.tile)!,
                    size: size,
                  ),
                ),
                name: FittedName(
                  circle.name,
                  style: nameStyle,
                  center: true,
                  fillHeight: true,
                ),
                bottom: const SizedBox.shrink(),
              ),
            );
          },
        ),
      ),
    );
  }
}
