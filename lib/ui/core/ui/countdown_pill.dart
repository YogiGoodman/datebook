import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/ui/kind_icon.dart';
import 'package:material_ui/material_ui.dart';

/// How far away a date is, after its kind icon, in a capsule of the ink at
/// the circle mark's fill (D133).
class CountdownPill extends StatelessWidget {
  const CountdownPill({
    required this.label,
    required this.kind,
    required this.ink,
    required this.style,
    required this.iconSize,
    required this.gap,
    required this.padding,
    this.minWidth = 0,
    this.wraps = false,
    super.key,
  });

  final String label;
  final OccasionKind kind;
  final Color ink;
  final TextStyle style;
  final double iconSize;
  final double gap;
  final EdgeInsetsGeometry padding;

  /// Lets the pills of one list share a width (D133).
  final double minWidth;

  /// Lets the text wrap within a bounded width; off where the pill sizes
  /// itself beside other content.
  final bool wraps;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, style: style.copyWith(color: ink));
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: ink.withValues(alpha: AppColors.barFillAlpha),
          shape: const StadiumBorder(),
        ),
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: [
              KindIcon(kind: kind, color: ink, size: iconSize),
              if (wraps) Flexible(child: text) else text,
            ],
          ),
        ),
      ),
    );
  }

  /// The width a pill needs for [label] with these measures, so a list can
  /// give every pill the widest one's.
  static double widthOf(
    String label, {
    required TextStyle style,
    required TextScaler scaler,
    required TextDirection direction,
    required double iconSize,
    required double gap,
    required EdgeInsets padding,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textScaler: scaler,
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final width = painter.width + iconSize + gap + padding.horizontal;
    painter.dispose();
    return width.ceilToDouble();
  }
}
