import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/neutral_card.dart';
import 'package:material_ui/material_ui.dart';

/// After the last card: what was seen, how many, and the way back (D63,
/// D64, D75, D83); on the Circles side also New circle (D108).
class ClosingCard extends StatelessWidget {
  const ClosingCard({
    required this.title,
    required this.line,
    required this.backLabel,
    this.onBack,
    this.secondaryLabel,
    this.onSecondary,
    super.key,
  });

  final String title;
  final String line;
  final String backLabel;
  final VoidCallback? onBack;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final colors = neutralCardColors(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final secondaryInk = highContrast
        ? colors.ink
        : colors.ink.withValues(alpha: AppColors.secondaryInkAlpha);
    final buttonFill = highContrast
        ? colors.ink
        : Color.lerp(colors.fill, colors.ink, AppColors.closingButtonAlpha)!;
    return CardSurface(
      fill: colors.fill,
      ink: colors.ink,
      edge: colors.edge,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DotPattern(
                Color.lerp(colors.fill, colors.ink, AppDepth.closingPattern)!,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppText.of(context).screenTitle
                        .copyWith(color: colors.ink),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    line,
                    style: AppText.of(context).body
                        .copyWith(color: secondaryInk),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(
                        AppSizes.minTarget,
                        AppSizes.minTarget,
                      ),
                      backgroundColor: buttonFill,
                      foregroundColor: highContrast ? colors.fill : colors.ink,
                    ),
                    onPressed: onBack,
                    child: Text(backLabel),
                  ),
                  if (secondaryLabel case final label?)
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          AppSizes.minTarget,
                          AppSizes.minTarget,
                        ),
                        foregroundColor: colors.ink,
                      ),
                      onPressed: onSecondary,
                      child: Text(label),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DotPattern extends CustomPainter {
  _DotPattern(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final shape = RRect.fromRectAndRadius(Offset.zero & size, AppRadii.card);
    const step = AppSizes.patternGrid;
    for (var y = step / 2; y < size.height; y += step) {
      for (var x = step / 2; x < size.width; x += step) {
        final dot = Offset(x, y);
        if (shape.contains(dot)) {
          canvas.drawCircle(dot, AppSizes.patternDot / 2, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_DotPattern old) => old.color != color;
}
