import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Initials on a two-tone fill of the card's hue (D05, D82). Decorative: the
/// card's sentence already names the person.
class FaceSphere extends StatelessWidget {
  const FaceSphere({
    required this.initials,
    required this.colors,
    required this.size,
    super.key,
  });

  /// Initials are 76pt on a 196pt sphere.
  static const initialsRatio = 76 / 196;

  final String initials;
  final List<Color> colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
          ),
          child: Center(
            child: Text(
              initials,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: AppColors.sphereInitials,
                fontSize: size * initialsRatio,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
