import 'dart:math' as math;

import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

enum WindowClass { compact, medium, expanded }

/// Size classes, never device checks (D15).
WindowClass windowClassOf(double width) => width < AppBreakpoints.medium
    ? WindowClass.compact
    : width < AppBreakpoints.expanded
    ? WindowClass.medium
    : WindowClass.expanded;

/// One card behind under 480pt tall, two otherwise.
int behindCountFor(double windowHeight) =>
    windowHeight < AppBreakpoints.compactHeight ? 1 : 2;

/// The front card's rest position inside [area], the space between the
/// segmented control and the bottom bar, leaving room for the edges of the
/// cards behind (D73, D74).
Rect cardRect(Size area, {required int behindCount}) {
  final top = behindCount > 1 ? AppSizes.stackEdgeFar : AppSizes.stackEdgeNear;
  final width = math.max(
    0.0,
    math.min(area.width - 2 * AppSizes.cardMargin, AppSizes.cardMaxWidth),
  );
  return Rect.fromLTWH(
    (area.width - width) / 2,
    top,
    width,
    math.max(0.0, area.height - top),
  );
}
