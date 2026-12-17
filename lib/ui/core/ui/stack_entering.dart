import 'dart:math' as math;

import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:flutter/widgets.dart';

/// A stack's card sliding down into place from under what sits above it,
/// a little after the one before (D43, D122).
class StackEntering extends StatelessWidget {
  const StackEntering({
    required this.animation,
    required this.index,
    required this.child,
    this.peeks,
    super.key,
  });

  /// Null, or with Reduce Motion, shows the card in place.
  final Animation<double>? animation;
  final int index;
  final Widget child;

  /// How far it slides, in peeks; by default one more than [index].
  final int? peeks;

  @override
  Widget build(BuildContext context) {
    // One tree shape either way, so a stack inside keeps its state.
    final entering = MediaQuery.disableAnimationsOf(context) ? null : animation;
    final total = AppMotion.expandDuration.inMicroseconds;
    final start =
        AppMotion.circleStagger.inMicroseconds *
        math.min(index, AppMotion.circleStaggered - 1) /
        total;
    final curved = CurvedAnimation(
      parent: entering ?? kAlwaysCompleteAnimation,
      curve: Interval(start, 1, curve: AppMotion.expandCurve),
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) => Transform.translate(
        offset: Offset(
          0,
          -AppSizes.stackPeek * (peeks ?? index + 1) * (1 - curved.value),
        ),
        child: child,
      ),
      child: child,
    );
  }
}
