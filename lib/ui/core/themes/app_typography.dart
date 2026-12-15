import 'package:material_ui/material_ui.dart';

/// No font family, so each platform uses its system font (D01, D02, D03).
abstract final class AppTypography {
  static const cardName = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.1,
  );

  static const cardMeaning = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );

  static const cardDetail = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  static const dateTileDay = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
  );

  static const dateTileMonth = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.44,
  );

  static const screenTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );

  /// A sheet's title between Cancel and Save, as in an iOS navigation bar.
  static const sheetTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
  );

  static const body = TextStyle(fontSize: 17, fontWeight: FontWeight.w400);
}
