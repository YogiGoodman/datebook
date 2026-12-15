import 'dart:math';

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
/// is wider than [width].
double fittedSize(
  String text,
  TextStyle style,
  double width,
  TextScaler scaler,
  TextDirection direction,
) {
  // A point short of the edge, so rounding never tips a word over.
  final room = width - 1;
  var size = style.fontSize!;
  while (size > 1 &&
      widestWord(text, style.copyWith(fontSize: size), scaler, direction) >
          room) {
    size -= 1;
  }
  return size;
}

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
      final fitted = fittedSize(
        text,
        style,
        constraints.maxWidth,
        MediaQuery.textScalerOf(context),
        Directionality.of(context),
      );
      return Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: style.copyWith(fontSize: fitted),
      );
    },
  );
}
