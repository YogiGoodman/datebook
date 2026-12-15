import 'package:flutter/services.dart';

/// The only four haptic moments (D29, D76). Flutter's built-ins map to the
/// system's own constants on both platforms.
abstract final class AppHaptics {
  static Future<void> threshold() => HapticFeedback.lightImpact();
  static Future<void> saved() => HapticFeedback.successNotification();
  static Future<void> selection() => HapticFeedback.selectionClick();
  static Future<void> riffleLanded() => HapticFeedback.lightImpact();
}
