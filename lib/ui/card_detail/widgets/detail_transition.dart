import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The card grows from its frame through a `Hero` while the detail's
/// contents fade in; with Reduce Motion the whole page cross-fades (D23).
Page<void> detailPage(
  BuildContext context, {
  required LocalKey key,
  required Widget child,
}) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  final duration = reduceMotion ? AppMotion.fade : AppMotion.expandDuration;
  return CustomTransitionPage<void>(
    key: key,
    opaque: false,
    barrierColor: null,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    child: HeroMode(enabled: !reduceMotion, child: child),
    transitionsBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
