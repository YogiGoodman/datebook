import 'dart:math';

import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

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

/// The largest whole font size, up to [style]'s, at which no word of [text]
/// is wider than [width], though never below [AppSizes.nameMinScale] of it:
/// past that a word wraps inside itself (D87).
double fittedSize(
  String text,
  TextStyle style,
  double width,
  TextScaler scaler,
  TextDirection direction,
) {
  // A point short of the edge, so rounding never tips a word over.
  final room = width - 1;
  final floor = (style.fontSize! * AppSizes.nameMinScale).ceilToDouble();
  var size = style.fontSize!;
  while (size > floor &&
      widestWord(text, style.copyWith(fontSize: size), scaler, direction) >
          room) {
    size -= 1;
  }
  return size;
}

/// The height of one line of [style] at [scaler].
double lineHeight(TextStyle style, TextScaler scaler, TextDirection direction) {
  final painter = TextPainter(
    text: TextSpan(text: ' ', style: style),
    textDirection: direction,
    textScaler: scaler,
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}

/// Text that wraps only between words: a word wider than the line shrinks
/// to fit instead of breaking, as `adjustsFontSizeToFitWidth` does on iOS,
/// down to `minimumScaleFactor` (D87).
class FittedName extends StatelessWidget {
  const FittedName(
    this.text, {
    required this.style,
    this.center = false,
    this.fillHeight = false,
    this.maxLines,
    super.key,
  });

  final String text;
  final TextStyle style;
  final bool center;

  /// Takes as many lines as the height allows, ending the last in an
  /// ellipsis; screen readers still read the whole name.
  final bool fillHeight;

  /// A fixed cap, as on a card laid out side by side.
  final int? maxLines;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final fitted = fittedSize(
        text,
        style,
        constraints.maxWidth,
        MediaQuery.textScalerOf(context),
        Directionality.of(context),
      );
      final sized = style.copyWith(fontSize: fitted);
      var lines = maxLines;
      if (fillHeight && constraints.hasBoundedHeight) {
        final line = lineHeight(
          sized,
          MediaQuery.textScalerOf(context),
          Directionality.of(context),
        );
        // A hair of slack, so rounding never drops a line that fits.
        lines = max(1, ((constraints.maxHeight + 0.5) / line).floor());
      }
      return Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: sized,
        maxLines: lines,
        overflow: lines == null ? null : TextOverflow.ellipsis,
      );
    },
  );
}
