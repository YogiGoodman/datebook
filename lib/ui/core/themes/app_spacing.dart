import 'package:material_ui/material_ui.dart';

/// The 8-point grid with 4-point half steps (D18).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
}

/// Fixed sizes (docs/design/design-system.md#space-size-and-shape).
abstract final class AppSizes {
  /// Smallest touch target, with [AppSpacing.s] between targets (D17).
  static const double minTarget = 48;

  /// Widest a card gets on medium and expanded windows (D73, D74).
  static const double cardMaxWidth = 430;

  /// Card margin on each side in compact windows (D73).
  static const double cardMargin = 28;

  /// Face sphere on phones; shrinks at large text sizes.
  static const double sphere = 196;
}

/// Window size class breakpoints in logical pixels (D15).
abstract final class AppBreakpoints {
  /// Windows at least this wide are medium.
  static const double medium = 600;

  /// Windows at least this wide are expanded.
  static const double expanded = 840;
}

/// The radius family (D10).
abstract final class AppRadii {
  static const card = Radius.circular(32);
  static const tile = Radius.circular(16);

  /// Top corners of sheets.
  static const sheet = Radius.circular(24);
}

/// Shadows (D12).
abstract final class AppShadows {
  /// The one soft card shadow: 24 blur at 12% opacity.
  static const card = [BoxShadow(color: Color(0x1F000000), blurRadius: 24)];
}
