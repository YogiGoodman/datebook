import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/neutral_card.dart';
import 'package:material_ui/material_ui.dart';

/// A label, one line, one primary action and at most one secondary, in the
/// card's shape (D48). A null callback shows the action disabled.
class EmptyCard extends StatelessWidget {
  const EmptyCard({
    required this.title,
    required this.line,
    required this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    super.key,
  });

  final String title;
  final String line;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final colors = neutralCardColors(context);
    final secondaryInk = MediaQuery.highContrastOf(context)
        ? colors.ink
        : colors.ink.withValues(alpha: AppColors.secondaryInkAlpha);
    const minSize = Size(AppSizes.minTarget, AppSizes.minTarget);
    return CardSurface(
      fill: colors.fill,
      ink: colors.ink,
      edge: colors.edge,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppText.of(context).screenTitle
                      .copyWith(color: colors.ink),
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                line,
                textAlign: TextAlign.center,
                style: AppText.of(context).body.copyWith(color: secondaryInk),
              ),
              const SizedBox(height: AppSpacing.l),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: minSize,
                  backgroundColor: colors.ink,
                  foregroundColor: colors.fill,
                ),
                onPressed: onPrimary,
                child: Text(primaryLabel),
              ),
              if (secondaryLabel case final label?) ...[
                const SizedBox(height: AppSpacing.s),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: minSize,
                    foregroundColor: colors.ink,
                  ),
                  onPressed: onSecondary,
                  child: Text(label),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
