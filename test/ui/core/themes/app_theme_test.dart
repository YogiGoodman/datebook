import 'dart:math';

import 'package:datebook/domain/models/card_color.dart';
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

  test('D89 a filled field stands apart from the page in both themes', () {
    for (final theme in [
      AppTheme.light(),
      AppTheme.dark(platform: TargetPlatform.android),
    ]) {
      expect(
        theme.colorScheme.surfaceContainerHighest,
        isNot(theme.colorScheme.surface),
      );
    }
  });

  test('the palette has the twelve card colours in hue order (D06, D125)', () {
    expect(CardPalette.values.map((s) => s.name), [
      'peach',
      'coral',
      'butter',
      'sand',
      'sage',
      'mint',
      'lagoon',
      'sky',
      'periwinkle',
      'lilac',
      'orchid',
      'rose',
    ]);
    expect(
      CardPalette.values.map((s) => s.name),
      CardColor.values.map((c) => c.name),
    );
  });

  test('a swatch picks fill and ink by brightness', () {
    const peach = CardPalette.peach;

    expect(peach.fill(Brightness.light), const Color(0xFFF7D0AE));
    expect(peach.ink(Brightness.dark), const Color(0xFFFBE3D2));
  });

  test('D91 the dark card colours sit at one tone and pass AA', () {
    double contrast(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
    }

    expect(
      [for (final swatch in CardPalette.values) swatch.fill(Brightness.dark)],
      const [
        Color(0xFF743411),
        Color(0xFF73332F),
        Color(0xFF5B4300),
        Color(0xFF534432),
        Color(0xFF24502C),
        Color(0xFF00504C),
        Color(0xFF074E5B),
        Color(0xFF21467D),
        Color(0xFF3D4375),
        Color(0xFF553782),
        Color(0xFF66355E),
        Color(0xFF7E2648),
      ],
    );
    for (final swatch in CardPalette.values) {
      final fill = swatch.fill(Brightness.dark);
      final ink = swatch.ink(Brightness.dark);
      final secondary = Color.alphaBlend(
        ink.withValues(alpha: AppColors.secondaryInkAlpha),
        fill,
      );
      expect(
        contrast(ink, fill),
        greaterThanOrEqualTo(7.3),
        reason: swatch.name,
      );
      final y = fill.computeLuminance();
      final tone = y > 216 / 24389 ? 116 * pow(y, 1 / 3) - 16 : y * 24389 / 27;
      expect(tone, closeTo(30, 0.5), reason: swatch.name);
      expect(
        contrast(secondary, fill),
        greaterThanOrEqualTo(4.5),
        reason: swatch.name,
      );
    }
  });

  test('D04 D125 every light card colour passes AA, initials included', () {
    double contrast(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
    }

    for (final swatch in CardPalette.values) {
      final fill = swatch.fill(Brightness.light);
      final ink = swatch.ink(Brightness.light);
      final secondary = Color.alphaBlend(
        ink.withValues(alpha: AppColors.secondaryInkAlpha),
        fill,
      );
      final sphere = swatch.sphere(Brightness.light).first;
      expect(contrast(ink, fill), greaterThanOrEqualTo(9), reason: swatch.name);
      expect(
        contrast(secondary, fill),
        greaterThanOrEqualTo(4.5),
        reason: swatch.name,
      );
      expect(
        contrast(const Color(0xFFFFFFFF), sphere),
        greaterThanOrEqualTo(3),
        reason: swatch.name,
      );
    }
  });
}
