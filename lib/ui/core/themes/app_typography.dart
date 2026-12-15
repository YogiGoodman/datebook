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

  /// SF Pro tracking in points by size, from the HIG; 80 and up is 0 (D93).
  static const _appleTracking = <int, double>{
    6: 0.24,
    7: 0.23,
    8: 0.21,
    9: 0.17,
    10: 0.12,
    11: 0.06,
    12: 0.0,
    13: -0.08,
    14: -0.15,
    15: -0.23,
    16: -0.31,
    17: -0.43,
    18: -0.44,
    19: -0.45,
    20: -0.45,
    21: -0.36,
    22: -0.26,
    23: -0.1,
    24: 0.07,
    25: 0.15,
    26: 0.22,
    27: 0.29,
    28: 0.38,
    29: 0.4,
    30: 0.4,
    31: 0.39,
    32: 0.41,
    33: 0.4,
    34: 0.4,
    35: 0.38,
    36: 0.37,
    37: 0.36,
    38: 0.37,
    39: 0.38,
    40: 0.37,
    41: 0.36,
    42: 0.37,
    43: 0.38,
    44: 0.37,
    45: 0.35,
    46: 0.36,
    47: 0.37,
    48: 0.35,
    49: 0.33,
    50: 0.34,
    51: 0.35,
    52: 0.33,
    53: 0.31,
    54: 0.32,
    56: 0.3,
    58: 0.28,
    60: 0.26,
    62: 0.24,
    64: 0.22,
    66: 0.19,
    68: 0.17,
    70: 0.14,
    72: 0.14,
    76: 0.07,
    80: 0.0,
  };

  static double appleTracking(double size) {
    final rounded = size.round();
    final key = _appleTracking.keys.lastWhere(
      (k) => k <= rounded,
      orElse: () => _appleTracking.keys.first,
    );
    return _appleTracking[key]!;
  }

  /// [style] with Apple's tracking on iOS, unless it sets its own (D93).
  static TextStyle forPlatform(TextStyle style, TargetPlatform platform) =>
      platform == TargetPlatform.iOS &&
          style.letterSpacing == null &&
          style.fontSize != null
      ? style.copyWith(letterSpacing: appleTracking(style.fontSize!))
      : style;
}

/// The [AppTypography] styles for the theme's platform.
@immutable
class AppText extends ThemeExtension<AppText> {
  AppText(TargetPlatform platform)
    : cardName = AppTypography.forPlatform(AppTypography.cardName, platform),
      cardMeaning = AppTypography.forPlatform(
        AppTypography.cardMeaning,
        platform,
      ),
      cardDetail = AppTypography.forPlatform(
        AppTypography.cardDetail,
        platform,
      ),
      dateTileDay = AppTypography.forPlatform(
        AppTypography.dateTileDay,
        platform,
      ),
      dateTileMonth = AppTypography.forPlatform(
        AppTypography.dateTileMonth,
        platform,
      ),
      screenTitle = AppTypography.forPlatform(
        AppTypography.screenTitle,
        platform,
      ),
      sheetTitle = AppTypography.forPlatform(
        AppTypography.sheetTitle,
        platform,
      ),
      body = AppTypography.forPlatform(AppTypography.body, platform);

  final TextStyle cardName;
  final TextStyle cardMeaning;
  final TextStyle cardDetail;
  final TextStyle dateTileDay;
  final TextStyle dateTileMonth;
  final TextStyle screenTitle;
  final TextStyle sheetTitle;
  final TextStyle body;

  static AppText of(BuildContext context) => fromTheme(Theme.of(context));

  static AppText fromTheme(ThemeData theme) => theme.extension<AppText>()!;

  @override
  AppText copyWith() => this;

  @override
  AppText lerp(AppText? other, double t) =>
      t < 0.5 || other == null ? this : other;
}
