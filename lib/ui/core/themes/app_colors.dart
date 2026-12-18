import 'package:datebook/domain/models/card_color.dart';
import 'package:material_ui/material_ui.dart';

/// Page and ink colours (D08, D64).
abstract final class AppColors {
  static const pageLight = Color(0xFFFBFAF7);
  static const pageDark = Color(0xFF1C1C1E);
  static const pageDarkIOS = Color(0xFF000000);
  static const inkOnPageLight = Color(0xFF1C1C1E);
  static const inkOnPageDark = Color(0xFFFBFAF7);
  static const secondaryInkAlpha = 0.75;

  /// The candle's flame, the same on every card and in both themes (D131).
  static const flameOuter = Color(0xFFF2A23A);
  static const flameInner = Color(0xFFFFE3A1);
  static const balloonHighlight = Color(0xFFFFFFFF);
  static const balloonHighlightAlpha = 0.35;
  static const balloonStringAlpha = 0.35;

  /// A filled field's container: Material's neutral tone 90 and tone 22 (D89).
  static const fieldLight = Color(0xFFE2E2E2);
  static const fieldDark = Color(0xFF353535);

  /// Android's form, in Material's neutral tones nearest Apple's (D92): the
  /// sheet at tone 94 and 12, groups at 100 and 17, the second text level at
  /// 30 and 80, dividers at 80 and 30.
  static const formSheetLight = Color(0xFFEEEEEE);
  static const formSheetDark = Color(0xFF1F1F1F);
  static const formGroupLight = Color(0xFFFFFFFF);
  static const formGroupDark = Color(0xFF2A2A2A);
  static const secondaryLight = Color(0xFF474747);
  static const secondaryDark = Color(0xFFC6C6C6);
  static const dividerLight = Color(0xFFC6C6C6);
  static const dividerDark = Color(0xFF474747);

  /// A hint inside a field, lighter than the second text level.
  static const hintAlpha = 0.6;

  /// A control that can't be used yet, such as Save before a name and date.
  static const dimmedAlpha = 0.4;

  /// A bar button's container on the opened card, as a share of its ink
  /// (D97).
  static const barFillAlpha = 0.14;
  static const sphereInitials = Color(0xFFFFFFFF);

  /// What fills are mixed towards to darken them.
  static const shade = Color(0xFF000000);
  static const closingCardLight = Color(0xFFFBFAF7);
  static const closingCardDark = Color(0xFF1C1C1E);
  static const segmentTrackAlpha = 0.06;
  static const closingButtonAlpha = 0.10;
}

/// How far colours are mixed for depth and shading (D24, D55, D80 to D83).
abstract final class AppDepth {
  /// Share's picture: the glow behind the face, the rings around it, the
  /// face's ring and the name of the app (D124).
  static const shareGlow = 0.55;
  static const shareEdge = 0.06;
  static const shareRingInk = 0.10;
  static const shareSphereRing = 0.9;
  static const shareMarkInk = 0.45;
  static const near = 0.25;
  static const far = 0.5;
  static const leftPile = 0.4;
  static const pageTint = 0.12;
  static const pressedDarken = 0.08;
  static const sphereLightStart = 0.55;
  static const sphereLightEnd = 0.70;
  static const sphereDarkStart = 0.15;
  static const sphereDarkEnd = 0.20;
  static const closingPattern = 0.06;
  static const tile = 0.5;
  static const hairline = 0.12;
  static const inactiveDot = 0.3;

  /// The balloons' second and third colours: the accent mixed towards the
  /// fill or the ink, and the candle's stripe towards white (D131).
  static const balloonLightMid = 0.45;
  static const balloonLightDeep = 0.35;
  static const balloonDarkMid = 0.5;
  static const balloonDarkDeep = 0.35;
  static const candleStripe = 0.55;

  /// How much of the page covers the stack while search is empty (spec 011).
  static const searchScrim = 0.7;

  /// iOS's note: a frosted page-coloured capsule (D123).
  static const noteFill = 0.72;
  static const noteBlur = 20.0;
}

@immutable
/// A card fill and ink for each theme (D06).
final class CardSwatch {
  const CardSwatch({
    required this.name,
    required this.light,
    required this.inkLight,
    required this.dark,
    required this.inkDark,
    required this.accentLight,
    required this.accentDark,
  });

  /// As stored in `people.color`.
  final String name;
  final Color light;
  final Color inkLight;
  final Color dark;
  final Color inkDark;

  /// The border of the card on the day itself: L* 45 in light, 75 in dark,
  /// at least 3:1 against the fill (D127).
  final Color accentLight;
  final Color accentDark;

  Color accent(Brightness brightness) =>
      brightness == Brightness.dark ? accentDark : accentLight;

  Color fill(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  Color ink(Brightness brightness) =>
      brightness == Brightness.dark ? inkDark : inkLight;

  /// Three balloons in the card's own hue (D131).
  List<Color> balloons(Brightness brightness) {
    final accent = this.accent(brightness);
    return brightness == Brightness.dark
        ? [
            accent,
            Color.lerp(accent, inkDark, AppDepth.balloonDarkMid)!,
            Color.lerp(accent, dark, AppDepth.balloonDarkDeep)!,
          ]
        : [
            accent,
            Color.lerp(accent, light, AppDepth.balloonLightMid)!,
            Color.lerp(accent, inkLight, AppDepth.balloonLightDeep)!,
          ];
  }

  /// The candle's two stripes (D131).
  (Color, Color) candle(Brightness brightness) {
    final accent = this.accent(brightness);
    return (
      accent,
      Color.lerp(accent, AppColors.balloonHighlight, AppDepth.candleStripe)!,
    );
  }

  /// The face sphere's diagonal fill (D82).
  List<Color> sphere(Brightness brightness) => brightness == Brightness.dark
      ? [
          Color.lerp(dark, inkDark, AppDepth.sphereDarkStart)!,
          Color.lerp(dark, AppColors.shade, AppDepth.sphereDarkEnd)!,
        ]
      : [
          Color.lerp(light, inkLight, AppDepth.sphereLightStart)!,
          Color.lerp(light, inkLight, AppDepth.sphereLightEnd)!,
        ];
}

/// Every pair passes WCAG AA in both themes (D04, D05); dark fills at tone 30 (D91).
abstract final class CardPalette {
  static const peach = CardSwatch(
    name: 'peach',
    light: Color(0xFFF7D0AE),
    inkLight: Color(0xFF4A2310),
    dark: Color(0xFF743411),
    inkDark: Color(0xFFFBE3D2),
    accentLight: Color(0xFFA1572F),
    accentDark: Color(0xFFFAA478),
  );
  static const butter = CardSwatch(
    name: 'butter',
    light: Color(0xFFF3E1B3),
    inkLight: Color(0xFF3E2C06),
    dark: Color(0xFF5B4300),
    inkDark: Color(0xFFF8EDCB),
    accentLight: Color(0xFF85661A),
    accentDark: Color(0xFFDBB365),
  );
  static const sage = CardSwatch(
    name: 'sage',
    light: Color(0xFFCFE5CC),
    inkLight: Color(0xFF1C3A1A),
    dark: Color(0xFF24502C),
    inkDark: Color(0xFFDDEFD9),
    accentLight: Color(0xFF2D793E),
    accentDark: Color(0xFF7ECA88),
  );
  static const mint = CardSwatch(
    name: 'mint',
    light: Color(0xFFCBE6E3),
    inkLight: Color(0xFF0F3532),
    dark: Color(0xFF00504C),
    inkDark: Color(0xFFD6F0EC),
    accentLight: Color(0xFF0B7772),
    accentDark: Color(0xFF0BCEC5),
  );
  static const sky = CardSwatch(
    name: 'sky',
    light: Color(0xFFC9DBF2),
    inkLight: Color(0xFF16304F),
    dark: Color(0xFF21467D),
    inkDark: Color(0xFFDCE8F8),
    accentLight: Color(0xFF3C6AB4),
    accentDark: Color(0xFF9BB8FF),
  );
  static const lilac = CardSwatch(
    name: 'lilac',
    light: Color(0xFFE1D3F1),
    inkLight: Color(0xFF30184F),
    dark: Color(0xFF553782),
    inkDark: Color(0xFFEAE0F7),
    accentLight: Color(0xFF7B5CA5),
    accentDark: Color(0xFFCDA9F9),
  );
  static const rose = CardSwatch(
    name: 'rose',
    light: Color(0xFFF4D3DE),
    inkLight: Color(0xFF4A1528),
    dark: Color(0xFF7E2648),
    inkDark: Color(0xFFF9E0E8),
    accentLight: Color(0xFFAD486C),
    accentDark: Color(0xFFFF9BBA),
  );

  static const coral = CardSwatch(
    name: 'coral',
    light: Color(0xFFFFC8BB),
    inkLight: Color(0xFF501B14),
    dark: Color(0xFF73332F),
    inkDark: Color(0xFFFFE4DE),
    accentLight: Color(0xFFAD4D47),
    accentDark: Color(0xFFFF9F96),
  );
  static const sand = CardSwatch(
    name: 'sand',
    light: Color(0xFFECDCCA),
    inkLight: Color(0xFF3A2911),
    dark: Color(0xFF534432),
    inkDark: Color(0xFFF5E9DC),
    accentLight: Color(0xFF8E621E),
    accentDark: Color(0xFFE4AF68),
  );
  static const lagoon = CardSwatch(
    name: 'lagoon',
    light: Color(0xFFB8E2EE),
    inkLight: Color(0xFF003342),
    dark: Color(0xFF074E5B),
    inkDark: Color(0xFFD9EFF5),
    accentLight: Color(0xFF087588),
    accentDark: Color(0xFF1CCAE9),
  );
  static const periwinkle = CardSwatch(
    name: 'periwinkle',
    light: Color(0xFFD5D4F5),
    inkLight: Color(0xFF24294E),
    dark: Color(0xFF3D4375),
    inkDark: Color(0xFFEAE9FB),
    accentLight: Color(0xFF5A65B0),
    accentDark: Color(0xFFAFB2FE),
  );
  static const orchid = CardSwatch(
    name: 'orchid',
    light: Color(0xFFF3CEEB),
    inkLight: Color(0xFF451D3F),
    dark: Color(0xFF66355E),
    inkDark: Color(0xFFFAE5F5),
    accentLight: Color(0xFF9A508E),
    accentDark: Color(0xFFEF9EE0),
  );

  /// In hue order, as the editor shows them (D125).
  static const values = [
    peach,
    coral,
    butter,
    sand,
    sage,
    mint,
    lagoon,
    sky,
    periwinkle,
    lilac,
    orchid,
    rose,
  ];

  static CardSwatch of(CardColor color) =>
      values.firstWhere((swatch) => swatch.name == color.name);
}
