import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Fill and ink of the cards drawn in the page's own neutral: the closing
/// and empty cards (D48, D64).
({Color fill, Color ink, Color edge}) neutralCardColors(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final fill = dark ? AppColors.closingCardDark : AppColors.closingCardLight;
  final ink = dark ? AppColors.inkOnPageDark : AppColors.inkOnPageLight;
  return (
    fill: fill,
    ink: ink,
    edge: Color.lerp(fill, ink, AppDepth.hairline)!,
  );
}
