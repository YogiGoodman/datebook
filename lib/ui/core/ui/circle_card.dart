import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/formatting.dart';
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
    this.onAddPeople,
    super.key,
  });

  final CircleView circle;

  /// With no one in the circle, its Add people button (D107).
  final VoidCallback? onAddPeople;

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
                  // The empty folder shows a person with a plus, so it adds.
                  child: GestureDetector(
                    onTap: onAddPeople,
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    child: FaceFolder(
                      faces: circle.faces,
                      fill: Color.lerp(fill, page, AppDepth.tile)!,
                      ink: ink,
                      size: size,
                    ),
                  ),
                ),
                name: FittedName(
                  circle.name,
                  style: nameStyle,
                  center: true,
                  fillHeight: true,
                ),
                bottom: _Footer(
                  circle: circle,
                  ink: ink,
                  onAddPeople: onAddPeople,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The circle's next date, or with no one in it "No one yet" and Add people
/// (D107).
class _Footer extends StatelessWidget {
  const _Footer({required this.circle, required this.ink, this.onAddPeople});

  final CircleView circle;
  final Color ink;
  final VoidCallback? onAddPeople;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final detail = AppText.of(context).cardDetail.copyWith(color: ink);
    if (circle.count == 0) {
      final label = Text(strings.circleAddPeople);
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: [
          Text(strings.circleEmpty, style: detail, textAlign: TextAlign.center),
          if (Theme.of(context).platform == TargetPlatform.iOS)
            CupertinoButton.tinted(
              minimumSize: const Size.square(AppSizes.barButton),
              borderRadius: const BorderRadius.all(
                Radius.circular(AppSizes.barButton / 2),
              ),
              color: ink,
              foregroundColor: ink,
              onPressed: onAddPeople,
              child: label,
            )
          else
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                backgroundColor: ink.withValues(alpha: AppColors.barFillAlpha),
                foregroundColor: ink,
              ),
              onPressed: onAddPeople,
              child: label,
            ),
        ],
      );
    }
    final days = circle.nextDays;
    final kind = circle.nextKind;
    if (days == null || kind == null) return const SizedBox.shrink();
    final names = joinNames(strings, circle.nextNames);
    final when = strings.whenCountdown(days);
    return Text(
      switch (kind) {
        OccasionKind.birthday => strings.circleNextBirthday(names, when),
        OccasionKind.anniversary => strings.circleNextAnniversary(names, when),
        OccasionKind.memorial => strings.circleNextMemorial(names, when),
        OccasionKind.other => strings.circleNextOther(
          names,
          circle.nextLabel ?? '',
          when,
        ),
      },
      style: detail,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}
