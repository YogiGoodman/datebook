import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A capsule with a dot in the circle's colour and the circle's name, so
/// colour is never the only cue (D61). With [onTap] it opens the circle,
/// its target at least 44pt tall (D109).
class CircleMarkLabel extends StatelessWidget {
  const CircleMarkLabel({
    required this.label,
    required this.dot,
    required this.ink,
    this.onTap,
    super.key,
  });

  final String label;
  final Color dot;
  final Color ink;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final capsule = DecoratedBox(
      decoration: ShapeDecoration(
        color: ink.withValues(alpha: AppColors.barFillAlpha),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: AppSizes.circleDot,
              child: DecoratedBox(
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.of(context).cardDetail.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
    final onTap = this.onTap;
    if (onTap == null) return capsule;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTarget),
        child: Align(alignment: AlignmentDirectional.centerEnd, child: capsule),
      ),
    );
  }
}
