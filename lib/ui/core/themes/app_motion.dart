import 'package:material_ui/material_ui.dart';

/// Springs for what a finger moves, easing for the rest (D19 to D24, D65).
abstract final class AppMotion {
  static final settle = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 350),
    bounce: 0.1,
  );

  static final returnToRest = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 300),
  );

  static final expand = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 450),
  );

  static const enter = Easing.emphasizedDecelerate;
  static const exit = Easing.emphasizedAccelerate;
  static const press = Durations.short2;
  static const fade = Durations.short3;
  static const tint = Durations.short4;
  static const pressedScale = 0.98;
  static const riffleCard = Duration(milliseconds: 160);
  static const riffleGap = Duration(milliseconds: 55);
  static const riffleMax = Duration(milliseconds: 450);
  static const riffleTurnDegrees = 95.0;
}
