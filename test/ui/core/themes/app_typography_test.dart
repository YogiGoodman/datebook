import 'package:datebook/ui/core/themes/app_theme.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The text theme as `Theme.of` gives it, with the typography merged in.
TextTheme shown(ThemeData theme) =>
    ThemeData.localize(theme, theme.typography.englishLike).textTheme;

void main() {
  group('FR-010 tracking on iOS (D93)', () {
    for (final theme in [
      AppTheme.light(platform: TargetPlatform.iOS),
      AppTheme.dark(platform: TargetPlatform.iOS),
    ]) {
      test('${theme.brightness.name} uses Apple tracking by size', () {
        final text = AppText.fromTheme(theme);
        expect(text.body.letterSpacing, -0.43);
        expect(text.sheetTitle.letterSpacing, -0.43);
        expect(text.cardDetail.letterSpacing, -0.23);
        expect(text.cardMeaning.letterSpacing, -0.26);
        expect(text.screenTitle.letterSpacing, 0.38);
        expect(text.dateTileDay.letterSpacing, 0.40);
        expect(shown(theme).bodyLarge!.letterSpacing, -0.43);
        expect(shown(theme).bodyMedium!.letterSpacing, -0.15);
        expect(shown(theme).labelLarge!.letterSpacing, -0.15);
      });
    }

    test('a style with its own tracking keeps it', () {
      final text = AppText.fromTheme(
        AppTheme.light(platform: TargetPlatform.iOS),
      );
      expect(text.cardName.letterSpacing, AppTypography.cardName.letterSpacing);
      expect(
        text.dateTileMonth.letterSpacing,
        AppTypography.dateTileMonth.letterSpacing,
      );
    });

    test('Android keeps Material tracking', () {
      final theme = AppTheme.light(platform: TargetPlatform.android);
      expect(AppText.fromTheme(theme).body, AppTypography.body);
      expect(shown(theme).bodyLarge!.letterSpacing, 0.5);
    });
  });
}
