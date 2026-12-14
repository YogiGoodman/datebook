import 'package:material_ui/material_ui.dart';

/// Durations, curves and springs (D19 to D23, D65).
///
/// Anything a finger moves uses a spring; anything the app moves on its own
/// uses Material easing. With Reduce Motion both become [fade] cross-fades.
abstract final class AppMotion {
  /// Next card settling after a swipe.
  static final settle = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 350),
    bounce: 0.1,
  );

  /// Card returning to rest after a cancelled swipe.
  static final returnToRest = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 300),
  );

  /// Card opening into its detail.
  static final expand = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 450),
  );

  /// Sheets and banners appearing.
  static const enter = Easing.emphasizedDecelerate;

  /// Sheets and banners leaving.
  static const exit = Easing.emphasizedAccelerate;

  /// Press scale-down to [pressedScale] (D24).
  static const press = Durations.short2;

  /// Reduce Motion cross-fades.
  static const fade = Durations.short3;

  /// Background tint following the front card.
  static const tint = Durations.short4;

  /// Scale of a pressed card (D24).
  static const pressedScale = 0.98;

  /// Back to today: each dealt card's turn, the gap between cards, and the
  /// most the whole riffle may take (D65).
  static const riffleCard = Duration(milliseconds: 160);
  static const riffleGap = Duration(milliseconds: 55);
  static const riffleMax = Duration(milliseconds: 450);
}
