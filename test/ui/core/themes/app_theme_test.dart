import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('the light theme uses the light page neutral', () {
    final theme = AppTheme.light();

    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, AppColors.pageLight);
    expect(theme.colorScheme.onSurface, AppColors.inkOnPageLight);
  });

  test('the dark theme is pure black on iOS (D08)', () {
    final theme = AppTheme.dark(platform: TargetPlatform.iOS);

    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppColors.pageDarkIOS);
  });

  test('the dark theme uses the dark neutral on Android', () {
    final theme = AppTheme.dark(platform: TargetPlatform.android);

    expect(theme.scaffoldBackgroundColor, AppColors.pageDark);
    expect(theme.colorScheme.onSurface, AppColors.inkOnPageDark);
  });

  test('the palette has the seven card colours in order (D06)', () {
    expect(CardPalette.values.map((s) => s.name), [
      'peach',
      'butter',
      'sage',
      'mint',
      'sky',
      'lilac',
      'rose',
    ]);
  });

  test('a swatch picks fill and ink by brightness', () {
    const peach = CardPalette.peach;

    expect(peach.fill(Brightness.light), const Color(0xFFF7D0AE));
    expect(peach.ink(Brightness.dark), const Color(0xFFFBE3D2));
  });
}
