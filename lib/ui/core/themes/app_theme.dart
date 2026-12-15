import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Follows the system light or dark setting (D07, D08, D09).
abstract final class AppTheme {
  static ThemeData light() => _build(
    brightness: Brightness.light,
    page: AppColors.pageLight,
    ink: AppColors.inkOnPageLight,
    field: AppColors.fieldLight,
  );

  static ThemeData dark({required TargetPlatform platform}) => _build(
    brightness: Brightness.dark,
    page: platform == TargetPlatform.iOS
        ? AppColors.pageDarkIOS
        : AppColors.pageDark,
    ink: AppColors.inkOnPageDark,
    field: AppColors.fieldDark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color page,
    required Color ink,
    required Color field,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: ink,
      onPrimary: page,
      secondary: ink,
      onSecondary: page,
      error: brightness == Brightness.dark
          ? const ColorScheme.dark().error
          : const ColorScheme.light().error,
      onError: brightness == Brightness.dark
          ? const ColorScheme.dark().onError
          : const ColorScheme.light().onError,
      surface: page,
      onSurface: ink,
      surfaceContainerHighest: field,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: page,
      textTheme: TextTheme(
        headlineMedium: AppTypography.screenTitle.copyWith(color: ink),
        bodyLarge: AppTypography.body.copyWith(color: ink),
      ),
    );
  }
}
