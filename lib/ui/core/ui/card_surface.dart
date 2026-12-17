import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The card shape every card shares: fill, radius, one shadow, and the
/// pressed and focused states ([card states](../../../../docs/reference/ux-decision-log.md#the-card)).
class CardSurface extends StatelessWidget {
  const CardSurface({
    required this.fill,
    required this.ink,
    required this.child,
    this.edge,
    this.glow,
    this.pressed = false,
    this.focused = false,
    super.key,
  });

  final Color fill;
  final Color ink;
  final Widget child;

  /// A hairline around cards drawn in the page's own colour (D64).
  final Color? edge;

  /// A soft light behind the face, on the day itself (D127).
  final Color? glow;
  final bool pressed;
  final bool focused;

  static const _radius = BorderRadius.all(AppRadii.card);
  static const _ringInset = -(AppSizes.focusGap + AppSizes.focusRing);

  @override
  Widget build(BuildContext context) {
    final shown = pressed
        ? Color.lerp(fill, AppColors.shade, AppDepth.pressedDarken)!
        : fill;
    return AnimatedScale(
      scale: pressed ? AppMotion.pressedScale : 1,
      duration: AppMotion.press,
      curve: Curves.decelerate,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: AppMotion.press,
              decoration: BoxDecoration(
                color: shown,
                gradient: glow == null
                    ? null
                    : RadialGradient(
                        center: const Alignment(0, -0.3),
                        colors: [glow!, shown],
                      ),
                borderRadius: _radius,
                boxShadow: AppShadows.card,
                border: edge == null
                    ? null
                    : Border.all(color: edge!, width: AppSizes.hairline),
              ),
            ),
          ),
          child,
          if (focused)
            Positioned.fill(
              left: _ringInset,
              top: _ringInset,
              right: _ringInset,
              bottom: _ringInset,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: ink, width: AppSizes.focusRing),
                    borderRadius: BorderRadius.all(
                      Radius.circular(AppRadii.card.x - _ringInset),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
