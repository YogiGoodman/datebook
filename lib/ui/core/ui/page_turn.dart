import 'dart:math' as math;

import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:flutter/widgets.dart';

/// [child] turning in from its left edge like one page of a book, the turn
/// of one riffle card (D65, D122). With Reduce Motion it doesn't turn.
class PageTurn extends StatelessWidget {
  const PageTurn({required this.animation, required this.child, super.key});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.riffleCurve,
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final degrees = AppMotion.riffleTurnDegrees * (1 - curved.value);
        if (degrees >= 90) return const SizedBox.shrink();
        return Transform(
          alignment: Alignment.centerLeft,
          transform: Matrix4.identity()
            ..setEntry(3, 2, AppMotion.rifflePerspective)
            ..rotateY(-degrees * math.pi / 180),
          child: child,
        );
      },
      child: child,
    );
  }
}
