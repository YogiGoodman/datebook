import 'package:material_ui/material_ui.dart';

/// Page and text colours (docs/design/design-system.md#colour).
abstract final class AppColors {
  /// The page's light neutral (D64).
  static const pageLight = Color(0xFFFBFAF7);

  /// The page's dark neutral on Android (D64).
  static const pageDark = Color(0xFF1C1C1E);

  /// The page's dark background on iOS: pure black (D08).
  static const pageDarkIOS = Color(0xFF000000);

  /// Text on the light page: the dark neutral.
  static const inkOnPageLight = Color(0xFF1C1C1E);

  /// Text on the dark page: the light neutral.
  static const inkOnPageDark = Color(0xFFFBFAF7);

  /// Secondary text is ink at 75% alpha; full ink with Increase Contrast.
  static const secondaryInkAlpha = 0.75;
}

/// One card colour: a fill and an ink colour for each theme (D06).
@immutable
final class CardSwatch {
  const CardSwatch({
    required this.name,
    required this.light,
    required this.inkLight,
    required this.dark,
    required this.inkDark,
  });

  /// The stored name, as in `people.color` (data model).
  final String name;
  final Color light;
  final Color inkLight;
  final Color dark;
  final Color inkDark;

  /// The fill for [brightness].
  Color fill(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// The ink for [brightness].
  Color ink(Brightness brightness) =>
      brightness == Brightness.dark ? inkDark : inkLight;
}

/// The seven tested card colours. Every pair passes WCAG AA in both themes
/// (D04, D05); measured ratios are in the UX decision log's colour table.
abstract final class CardPalette {
  static const peach = CardSwatch(
    name: 'peach',
    light: Color(0xFFF7D0AE),
    inkLight: Color(0xFF4A2310),
    dark: Color(0xFF5A3320),
    inkDark: Color(0xFFFBE3D2),
  );
  static const butter = CardSwatch(
    name: 'butter',
    light: Color(0xFFF3E1B3),
    inkLight: Color(0xFF3E2C06),
    dark: Color(0xFF4E3F17),
    inkDark: Color(0xFFF8EDCB),
  );
  static const sage = CardSwatch(
    name: 'sage',
    light: Color(0xFFCFE5CC),
    inkLight: Color(0xFF1C3A1A),
    dark: Color(0xFF26402A),
    inkDark: Color(0xFFDDEFD9),
  );
  static const mint = CardSwatch(
    name: 'mint',
    light: Color(0xFFCBE6E3),
    inkLight: Color(0xFF0F3532),
    dark: Color(0xFF1E4441),
    inkDark: Color(0xFFD6F0EC),
  );
  static const sky = CardSwatch(
    name: 'sky',
    light: Color(0xFFC9DBF2),
    inkLight: Color(0xFF16304F),
    dark: Color(0xFF233A5C),
    inkDark: Color(0xFFDCE8F8),
  );
  static const lilac = CardSwatch(
    name: 'lilac',
    light: Color(0xFFE1D3F1),
    inkLight: Color(0xFF30184F),
    dark: Color(0xFF3B2A57),
    inkDark: Color(0xFFEAE0F7),
  );
  static const rose = CardSwatch(
    name: 'rose',
    light: Color(0xFFF4D3DE),
    inkLight: Color(0xFF4A1528),
    dark: Color(0xFF5A2638),
    inkDark: Color(0xFFF9E0E8),
  );

  /// In palette order, which is also the tie-break order for new cards.
  static const values = [peach, butter, sage, mint, sky, lilac, rose];
}
