import 'dart:math';

import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/circle_mark.dart';
import 'package:datebook/ui/core/ui/countdown_pill.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/fitted_name.dart';
import 'package:datebook/ui/core/ui/name_room.dart';
import 'package:material_ui/material_ui.dart';

/// The card as it is being edited, kept the hero of the screen (D84): the
/// photo, name and what the date means, centred as on the card itself, at
/// least three quarters of its width tall; side by side in a short window.
class EditorHeader extends StatelessWidget {
  const EditorHeader({
    required this.names,
    required this.initials,
    required this.color,
    required this.lines,
    this.countdown = '',
    this.kind,
    this.circle,
    this.circleColor,
    this.photo,
    this.onPhoto,
    this.photoLabel,
    super.key,
  });

  final String names;
  final String initials;
  final CardColor color;

  /// What the date means, then when it is; either may be empty.
  final List<String> lines;

  /// How far away the date is, top left as on the card; empty without one.
  final String countdown;

  /// Shown before the countdown, as on the card (D133).
  final OccasionKind? kind;

  /// The circle mark, top right as on the card; null in none.
  final String? circle;
  final CardColor? circleColor;
  final String? photo;

  /// Null when the card can't have a photo, such as an anniversary.
  final VoidCallback? onPhoto;
  final String? photoLabel;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final swatch = CardPalette.of(color);
    final ink = swatch.ink(brightness);
    final window = MediaQuery.sizeOf(context);
    final sideBySide = window.height < AppBreakpoints.compactHeight;
    // Measured as drawn, so merged with the inherited style.
    final base = DefaultTextStyle.of(context).style;
    final nameStyle = base
        .merge(AppText.of(context).cardName)
        .copyWith(color: ink);
    final lineStyles = [
      base.merge(AppText.of(context).cardMeaning).copyWith(color: ink),
      base
          .merge(AppText.of(context).cardDetail)
          .copyWith(
            color: MediaQuery.highContrastOf(context)
                ? ink
                : ink.withValues(alpha: AppColors.secondaryInkAlpha),
          ),
    ];
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    _Photo photoOf(double size) => _Photo(
      initials: initials,
      photo: photo,
      colors: swatch.sphere(brightness),
      fill: swatch.fill(brightness),
      ink: ink,
      label: photoLabel,
      onTap: onPhoto,
      size: size,
    );
    // Larger text takes room from the photo first, as on the card.
    final sphereMax = (AppSizes.editorSphere / textScale).clamp(
      AppSizes.editorSphereMin,
      AppSizes.editorSphere,
    );
    final hasLines = lines.any((line) => line.isNotEmpty);
    Widget linesFor(double width) {
      final name = fittedSize(
        names,
        nameStyle,
        width,
        MediaQuery.textScalerOf(context),
        Directionality.of(context),
      );
      // Lines shrink with the name, though not below their size at 100%
      // text, and never outgrow it.
      final shrink = max(1 / textScale, name / nameStyle.fontSize!);
      TextStyle sized(TextStyle style) =>
          style.copyWith(fontSize: min(style.fontSize! * shrink, name - 1));
      return Column(
        crossAxisAlignment: sideBySide
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.stretch,
        children: [
          for (final (i, line) in lines.indexed)
            if (line.isNotEmpty)
              FittedName(
                line,
                style: sized(lineStyles[min(i, 1)]),
                center: !sideBySide,
              ),
        ],
      );
    }

    final hasTop = countdown.isNotEmpty || circle != null;
    final top = hasTop
        ? Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: switch (kind) {
                    final kind? when countdown.isNotEmpty => CountdownPill(
                      label: countdown,
                      kind: kind,
                      ink: ink,
                      style: AppText.of(context).cardDetail,
                      iconSize: AppSizes.kindIcon,
                      gap: AppSizes.kindIconGap,
                      padding: AppSizes.cardPillPadding,
                      wraps: true,
                    ),
                    _ => Text(
                      countdown,
                      style: AppText.of(context).cardDetail
                          .copyWith(color: ink),
                    ),
                  },
                ),
              ),
              if (circle case final circle?)
                Flexible(
                  child: CircleMarkLabel(
                    label: circle,
                    dot: CardPalette.of(circleColor ?? color)
                        .sphere(brightness)
                        .first,
                    ink: ink,
                  ),
                ),
            ],
          )
        : const SizedBox.shrink();

    return CardSurface(
      fill: swatch.fill(brightness),
      ink: ink,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            if (sideBySide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (hasTop) ...[top, const SizedBox(height: AppSpacing.m)],
                  Row(
                    children: [
                      photoOf(AppSizes.editorSphereMin),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, text) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedName(
                                names,
                                style: nameStyle,
                                maxLines: AppSizes.nameLines,
                              ),
                              if (hasLines)
                                const SizedBox(height: AppSpacing.s),
                              linesFor(text.maxWidth),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }
            final scaler = MediaQuery.textScalerOf(context);
            final direction = Directionality.of(context);
            final fitted = nameStyle.copyWith(
              fontSize: fittedSize(names, nameStyle, width, scaler, direction),
            );
            return NameRoom(
              // The card keeps its proportion: a long name takes the
              // photo's room, not more of the screen (D84, D87).
              height:
                  min(
                    (width + 2 * AppSpacing.l) * AppSizes.editorCardRatio,
                    window.height * AppSizes.editorCardShare,
                  ) -
                  2 * AppSpacing.l,
              sphereMax: sphereMax,
              sphereMin: AppSizes.editorSphereMin,
              nameMinHeight:
                  AppSizes.nameLines * lineHeight(fitted, scaler, direction),
              gaps: (
                hasTop ? AppSpacing.m : 0,
                AppSpacing.m,
                hasLines ? AppSpacing.s : 0,
              ),
              spread: false,
              top: top,
              sphere: photoOf,
              name: FittedName(
                names,
                style: nameStyle,
                center: true,
                fillHeight: true,
              ),
              bottom: linesFor(width),
            );
          },
        ),
      ),
    );
  }
}

/// The sphere, which is also the button that picks a photo.
class _Photo extends StatelessWidget {
  const _Photo({
    required this.initials,
    required this.photo,
    required this.colors,
    required this.fill,
    required this.ink,
    required this.label,
    required this.onTap,
    required this.size,
  });

  final String initials;
  final String? photo;
  final List<Color> colors;
  final Color fill;
  final Color ink;
  final String? label;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final sphere = FaceSphere(
      initials: initials,
      photo: photo,
      colors: colors,
      size: size,
    );
    final tap = onTap;
    if (tap == null) return sphere;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: tap,
      child: InkResponse(
        onTap: tap,
        customBorder: const CircleBorder(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            sphere,
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: ink, width: AppSizes.hairline),
                ),
                child: SizedBox.square(
                  dimension: AppSizes.photoBadge,
                  child: Icon(
                    Icons.photo_camera_outlined,
                    size: AppSizes.photoBadgeIcon,
                    color: ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
