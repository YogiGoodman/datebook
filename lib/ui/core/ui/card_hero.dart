import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// The card that grows into its detail and shrinks back (spec 006 story 1).
/// Flies in a straight line on the expand spring.
class CardHero extends StatelessWidget {
  const CardHero({required this.occasionId, required this.child, super.key});

  final String occasionId;
  final Widget child;

  @override
  Widget build(BuildContext context) => Hero(
    tag: ('card', occasionId),
    curve: AppMotion.expandCurve,
    createRectTween: (begin, end) => RectTween(begin: begin, end: end),
    // In flight the card draws in the overlay, outside any Material, so it
    // brings one for its text styles.
    child: Material(type: MaterialType.transparency, child: child),
  );
}
