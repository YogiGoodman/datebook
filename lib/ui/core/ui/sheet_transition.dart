import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The editor and Settings rise from the bottom; with Reduce Motion they
/// fade (D23).
Page<T> sheetPage<T>(
  BuildContext context, {
  required LocalKey key,
  required Widget child,
}) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return CustomTransitionPage<T>(
    key: key,
    fullscreenDialog: true,
    transitionDuration: reduceMotion ? AppMotion.fade : AppMotion.sheetDuration,
    reverseTransitionDuration: reduceMotion
        ? AppMotion.fade
        : AppMotion.sheetDuration,
    child: child,
    transitionsBuilder: (context, animation, _, child) => reduceMotion
        ? FadeTransition(opacity: animation, child: child)
        : SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: AppMotion.enter,
                    reverseCurve: AppMotion.exit,
                  ),
                ),
            child: child,
          ),
  );
}
