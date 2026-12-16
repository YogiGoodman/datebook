import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/circle_view.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:material_ui/material_ui.dart';

/// A circle's faces in a folder tile, sized by how many: one large face, two
/// overlapping, three in a triangle, four in a 2 × 2 grid, as Messages draws
/// group photos; with no one, a dashed empty tile (D60, D107). Decorative:
/// the card's sentence names the circle.
class FaceFolder extends StatelessWidget {
  const FaceFolder({
    required this.faces,
    required this.fill,
    required this.ink,
    required this.size,
    super.key,
  });

  final List<CircleFace> faces;
  final Color fill;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final gap = size * AppSizes.folderGapRatio;
    final inner = size - 2 * gap;
    final radius = BorderRadius.circular(size * AppSizes.folderRadiusRatio);
    Widget face(CircleFace f, double width, {bool ring = false}) => Container(
      width: width,
      height: width,
      padding: ring ? EdgeInsets.all(gap / 2) : EdgeInsets.zero,
      decoration: ring
          ? BoxDecoration(color: fill, shape: BoxShape.circle)
          : null,
      child: FaceSphere(
        initials: f.initials,
        photo: f.photo,
        colors: CardPalette.of(f.color).sphere(brightness),
        size: ring ? width - gap : width,
      ),
    );
    final shown = faces.take(AppSizes.folderFaces).toList();
    final Widget content;
    switch (shown.length) {
      case 0:
        content = CustomPaint(
          painter: _DashedEdge(
            color: ink.withValues(alpha: AppColors.secondaryInkAlpha),
            radius: radius,
          ),
          child: Center(
            child: Icon(
              theme.platform == TargetPlatform.iOS
                  ? CupertinoIcons.person_add
                  : Icons.person_add_alt,
              color: ink.withValues(alpha: AppColors.secondaryInkAlpha),
              size: inner / 3,
            ),
          ),
        );
      case 1:
        content = Center(child: face(shown[0], inner * AppSizes.folderOneFace));
      case 2:
        final w = inner * AppSizes.folderTwoFaces;
        content = Stack(
          children: [
            PositionedDirectional(top: 0, start: 0, child: face(shown[0], w)),
            PositionedDirectional(
              bottom: 0,
              end: 0,
              child: face(shown[1], w, ring: true),
            ),
          ],
        );
      case 3:
        final w = inner * AppSizes.folderThreeFaces;
        content = Stack(
          children: [
            Positioned(top: 0, left: (inner - w) / 2, child: face(shown[0], w)),
            PositionedDirectional(
              bottom: 0,
              start: 0,
              child: face(shown[1], w, ring: true),
            ),
            PositionedDirectional(
              bottom: 0,
              end: 0,
              child: face(shown[2], w, ring: true),
            ),
          ],
        );
      default:
        final w = (inner - gap) / 2;
        content = Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final f in shown) face(f, w)],
        );
    }
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(gap),
        decoration: BoxDecoration(
          color: shown.isEmpty ? null : fill,
          borderRadius: radius,
        ),
        child: shown.isEmpty
            ? content
            : SizedBox.square(dimension: inner, child: content),
      ),
    );
  }
}

class _DashedEdge extends CustomPainter {
  _DashedEdge({required this.color, required this.radius});

  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.hairline * 2;
    final path = Path()..addRRect(radius.toRRect(Offset.zero & size));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 2 * AppSizes.folderDash) {
        canvas.drawPath(
          metric.extractPath(
            d,
            math.min(d + AppSizes.folderDash, metric.length),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DashedEdge old) =>
      old.color != color || old.radius != radius;
}
