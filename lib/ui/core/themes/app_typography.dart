import 'package:material_ui/material_ui.dart';

/// Text styles (docs/design/design-system.md#type).
///
/// No font family is set, so each platform uses its system font: SF Pro on
/// Apple, Roboto on Android (D01). Sizes are logical points and scale with
/// the person's text setting up to 200% (D03).
abstract final class AppTypography {
  /// The name on a card. Tight tracking: -2% of the size.
  static const cardName = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.1,
  );

  /// "Turns 60".
  static const cardMeaning = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );

  /// Countdown and detail line.
  static const cardDetail = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  /// The day number in the date tile.
  static const dateTileDay = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
  );

  /// The month in the date tile, uppercase with +12% tracking. The smallest
  /// text in the app (D02).
  static const dateTileMonth = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.44,
  );

  /// Screen titles.
  static const screenTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );

  /// Body text on plain screens such as settings and placeholders, at the
  /// platform's default reading size.
  static const body = TextStyle(fontSize: 17, fontWeight: FontWeight.w400);
}
