import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// One page per swipe, half a page or a fling commits (D54). A committed swipe
/// settles with [AppMotion.settle], a cancelled one returns with
/// [AppMotion.returnToRest]; past either end the platform's parent physics
/// bounce or clamp (D56).
class DeckPhysics extends ScrollPhysics {
  const DeckPhysics({required this.dragStartPage, super.parent});

  /// The page the current drag began on.
  final double Function() dragStartPage;

  @override
  DeckPhysics applyTo(ScrollPhysics? ancestor) =>
      DeckPhysics(dragStartPage: dragStartPage, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final width = position.viewportDimension;
    var page = position.pixels / width;
    final tolerance = toleranceFor(position);
    if (velocity < -tolerance.velocity) {
      page -= 0.5;
    } else if (velocity > tolerance.velocity) {
      page += 0.5;
    }
    final target = page.roundToDouble() * width;
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    final committed = target / width != dragStartPage().roundToDouble();
    return ScrollSpringSimulation(
      committed ? AppMotion.settle : AppMotion.returnToRest,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}
