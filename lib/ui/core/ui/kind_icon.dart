import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The emoji that says what kind of date a card is, at a glance: a cake for
/// a birthday, a heart for an anniversary, a green sprout for "In memory" and
/// sparkles for any other day, from the Fluent Emoji 3D set (D133).
/// Decorative: the card's words and its spoken sentence already name the
/// kind.
class KindIcon extends StatelessWidget {
  const KindIcon({required this.kind, required this.size, super.key});

  final OccasionKind kind;

  /// The text's glyph size; an emoji reads smaller than a solid shape, so
  /// it is drawn a little larger.
  final double size;

  static String asset(OccasionKind kind) => switch (kind) {
    OccasionKind.birthday => 'assets/kinds/cake.png',
    OccasionKind.anniversary => 'assets/kinds/heart.png',
    OccasionKind.memorial => 'assets/kinds/sprout.png',
    OccasionKind.other => 'assets/kinds/sparkles.png',
  };

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      asset(kind),
      width: size * AppSizes.kindEmojiScale,
      height: size * AppSizes.kindEmojiScale,
      filterQuality: FilterQuality.medium,
    ),
  );
}
