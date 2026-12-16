import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/circle_view.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:material_ui/material_ui.dart';

/// Up to four faces in a 2 × 2 tile, as iOS draws an app folder (D60).
/// Decorative: the card's sentence names the circle.
class FaceFolder extends StatelessWidget {
  const FaceFolder({
    required this.faces,
    required this.fill,
    required this.size,
    super.key,
  });

  final List<CircleFace> faces;
  final Color fill;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final gap = size * AppSizes.folderGapRatio;
    final face = (size - 3 * gap) / 2;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(gap),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(
            size * AppSizes.folderRadiusRatio,
          ),
        ),
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final f in faces.take(AppSizes.folderFaces))
              FaceSphere(
                initials: f.initials,
                photo: f.photo,
                colors: CardPalette.of(f.color).sphere(brightness),
                size: face,
              ),
          ],
        ),
      ),
    );
  }
}
