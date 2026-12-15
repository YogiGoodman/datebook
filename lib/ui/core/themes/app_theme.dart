import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Follows the system light or dark setting (D07, D08, D09).
abstract final class AppTheme {
  static ThemeData light({TargetPlatform? platform}) => _build(
    platform: platform ?? defaultTargetPlatform,
    brightness: Brightness.light,
    page: AppColors.pageLight,
    ink: AppColors.inkOnPageLight,
    field: AppColors.fieldLight,
    secondary: AppColors.secondaryLight,
    divider: AppColors.dividerLight,
  );

  static ThemeData dark({required TargetPlatform platform}) => _build(
    platform: platform,
    brightness: Brightness.dark,
    page: platform == TargetPlatform.iOS
        ? AppColors.pageDarkIOS
        : AppColors.pageDark,
    ink: AppColors.inkOnPageDark,
    field: AppColors.fieldDark,
    secondary: AppColors.secondaryDark,
    divider: AppColors.dividerDark,
  );

  static ThemeData _build({
    required TargetPlatform platform,
    required Brightness brightness,
    required Color page,
    required Color ink,
    required Color field,
    required Color secondary,
    required Color divider,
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
      onSurfaceVariant: secondary,
      outlineVariant: divider,
    );
    final theme = ThemeData(
      platform: platform,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: page,
      textTheme: TextTheme(
        headlineMedium: AppTypography.screenTitle.copyWith(color: ink),
        bodyLarge: AppTypography.body.copyWith(color: ink),
      ),
      extensions: [AppText(platform)],
    );
    if (platform != TargetPlatform.iOS) return theme;
    return theme.copyWith(
      // Sizes live in the typography's geometry until Theme.of merges them.
      textTheme: _appleTracked(
        theme.typography.englishLike.merge(theme.textTheme),
      ),
    );
  }

  static TextStyle? _track(TextStyle? style) => style?.copyWith(
    letterSpacing: AppTypography.appleTracking(style.fontSize!),
  );

  static TextTheme _appleTracked(TextTheme t) => t.copyWith(
    displayLarge: _track(t.displayLarge),
    displayMedium: _track(t.displayMedium),
    displaySmall: _track(t.displaySmall),
    headlineLarge: _track(t.headlineLarge),
    headlineMedium: _track(t.headlineMedium),
    headlineSmall: _track(t.headlineSmall),
    titleLarge: _track(t.titleLarge),
    titleMedium: _track(t.titleMedium),
    titleSmall: _track(t.titleSmall),
    bodyLarge: _track(t.bodyLarge),
    bodyMedium: _track(t.bodyMedium),
    bodySmall: _track(t.bodySmall),
    labelLarge: _track(t.labelLarge),
    labelMedium: _track(t.labelMedium),
    labelSmall: _track(t.labelSmall),
  );
}
