import 'dart:io';

import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A photo, or initials on a two-tone fill of the card's hue (D05, D82).
/// Decorative: the card's sentence already names the person.
class FaceSphere extends StatelessWidget {
  const FaceSphere({
    required this.initials,
    required this.colors,
    required this.size,
    this.photo,
    super.key,
  });

  /// Initials are 76pt on a 196pt sphere.
  static const initialsRatio = 76 / 196;

  final String initials;
  final List<Color> colors;
  final double size;

  /// A photo file's path; the initials show if it can't be read.
  final String? photo;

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
          child: switch (photo) {
            final path? => ClipOval(
              child: Image.file(
                File(path),
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (context, error, stack) => _initials,
              ),
            ),
            null => _initials,
          },
        ),
      ),
    );
  }

  Widget get _initials => Center(
    child: Text(
      initials,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        color: AppColors.sphereInitials,
        fontSize: size * initialsRatio,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
