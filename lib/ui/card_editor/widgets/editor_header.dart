import 'dart:math';

import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:material_ui/material_ui.dart';

/// The card as it is being edited: its colour, photo, name and what the
/// date means, in one row; stacked when a word wouldn't fit beside the
/// photo (HIG Typography, "consider using a stacked layout").
class EditorHeader extends StatelessWidget {
  const EditorHeader({
    required this.names,
    required this.initials,
    required this.color,
    required this.lines,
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
  final String? photo;

  /// Null when the card can't have a photo, such as an anniversary.
  final VoidCallback? onPhoto;
  final String? photoLabel;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final swatch = CardPalette.of(color);
    final ink = swatch.ink(brightness);
    // Measured as drawn, so merged with the inherited style.
    final base = DefaultTextStyle.of(context).style;
    final nameStyle = base
        .merge(AppTypography.screenTitle)
        .copyWith(color: ink);
    final lineStyles = [
      base.merge(AppTypography.cardMeaning).copyWith(color: ink),
      base
          .merge(AppTypography.cardDetail)
          .copyWith(
            color: MediaQuery.highContrastOf(context)
                ? ink
                : ink.withValues(alpha: AppColors.secondaryInkAlpha),
          ),
    ];
    final sphere = _Photo(
      initials: initials,
      photo: photo,
      colors: swatch.sphere(brightness),
      fill: swatch.fill(brightness),
      ink: ink,
      label: photoLabel,
      onTap: onPhoto,
    );

    return CardSurface(
      fill: swatch.fill(brightness),
      ink: ink,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scaler = MediaQuery.textScalerOf(context);
            final direction = Directionality.of(context);
            final beside =
                constraints.maxWidth - AppSizes.editorSphere - AppSpacing.m;
            final fitsBeside =
                widestWord(names, nameStyle, scaler, direction) <= beside &&
                [
                  for (final (i, line) in lines.indexed)
                    widestWord(line, lineStyles[min(i, 1)], scaler, direction),
                ].every((width) => width <= beside);
            final text = Column(
              crossAxisAlignment: fitsBeside
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                FittedName(names, style: nameStyle, center: !fitsBeside),
                for (final (i, line) in lines.indexed)
                  if (line.isNotEmpty)
                    FittedName(
                      line,
                      style: lineStyles[min(i, 1)],
                      center: !fitsBeside,
                    ),
              ],
            );
            return fitsBeside
                ? Row(
                    children: [
                      sphere,
                      const SizedBox(width: AppSpacing.m),
                      Expanded(child: text),
                    ],
                  )
                : Column(
                    children: [
                      sphere,
                      const SizedBox(height: AppSpacing.s),
                      text,
                    ],
                  );
          },
        ),
      ),
    );
  }
}

/// [text]'s width on one line, as laid out at [scaler].
double lineWidth(
  String text,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    textScaler: scaler,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// The widest single word of [text], as laid out at [scaler].
double widestWord(
  String text,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) => text
    .split(RegExp(r'\s+'))
    .map((word) => lineWidth(word, style, scaler, direction))
    .fold(0, max);

/// Text that wraps only between words: a word wider than the line shrinks
/// to fit instead of breaking, as `adjustsFontSizeToFitWidth` does on iOS.
class FittedName extends StatelessWidget {
  const FittedName(
    this.text, {
    required this.style,
    this.center = false,
    super.key,
  });

  final String text;
  final TextStyle style;
  final bool center;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scaler = MediaQuery.textScalerOf(context);
      final direction = Directionality.of(context);
      // A point short of the edge, so rounding never tips a word over.
      final room = constraints.maxWidth - 1;
      var fitted = style.fontSize!;
      while (fitted > 1 &&
          widestWord(
                text,
                style.copyWith(fontSize: fitted),
                scaler,
                direction,
              ) >
              room) {
        fitted -= 1;
      }
      return Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: style.copyWith(fontSize: fitted),
      );
    },
  );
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
  });

  final String initials;
  final String? photo;
  final List<Color> colors;
  final Color fill;
  final Color ink;
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sphere = FaceSphere(
      initials: initials,
      photo: photo,
      colors: colors,
      size: AppSizes.editorSphere,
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
