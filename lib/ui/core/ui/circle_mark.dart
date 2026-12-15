import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A dot in the circle's colour and the circle's name, so colour is never the
/// only cue (D61).
class CircleMarkLabel extends StatelessWidget {
  const CircleMarkLabel({
    required this.label,
    required this.dot,
    required this.ink,
    super.key,
  });

  final String label;
  final Color dot;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: AppSizes.circleDot,
          child: DecoratedBox(
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Flexible(
          child: Text(
            label,
            style: AppText.of(context).cardDetail.copyWith(color: ink),
          ),
        ),
      ],
    );
  }
}
