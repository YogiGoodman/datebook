import 'package:flutter/physics.dart';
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

  /// A circle's people coming out of its lid: 30ms apart, the first five
  /// only; with Reduce Motion a 150ms cross-fade (D43).
  static const circleStagger = Duration(milliseconds: 30);
  static const circleStaggered = 5;
  static const circleFade = Duration(milliseconds: 150);

  /// Switching to All dates: the view fades in over the first part of the
  /// move as each month's open card slides into place (D122).
  static const switchFadePart = 0.4;

  /// Coming up and Circles cross-fading, as peers (navigation model).
  static const segmentFade = Durations.short4;

  /// The editor sheet rising or falling.
  static const sheetDuration = Durations.medium2;

  /// How long a note's pill stays: Material's shortest snackbar (D123).
  static const noteShown = Duration(seconds: 4);
  static const pressedScale = 0.98;

  /// How much the detail shrinks when dragged down its full height.
  static const dismissShrink = 0.2;
  static const riffleCard = Duration(milliseconds: 160);
  static const riffleGap = Duration(milliseconds: 55);
  static const riffleMax = Duration(milliseconds: 450);
  static const riffleTurnDegrees = 95.0;
  static const riffleCurve = Curves.easeOut;

  /// Matrix4 entry (3, 2): how strongly a turning card foreshortens.
  static const rifflePerspective = 0.001;

  /// The duration [settle] is built with, for moves the app animates itself.
  static const settleDuration = Duration(milliseconds: 350);
  static final settleCurve = SpringCurve(settle, settleDuration);

  static const returnDuration = Duration(milliseconds: 300);
  static final returnCurve = SpringCurve(returnToRest, returnDuration);

  static const expandDuration = Duration(milliseconds: 450);

  /// The balloons' rise on the day itself (D131): each floats up from
  /// below the card on a soft spring, a little after the one before, and
  /// sways side to side, calming to still as it arrives. The sway is slower
  /// than a second a swing and dies away, never a steady 0.2 Hz wobble.
  static const balloonRise = Duration(milliseconds: 3600);
  static const balloonRiseFrom = 470.0;
  static final balloonSpring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 4,
    ratio: 0.86,
  );

  /// Points a second upward as each balloon is let go.
  static const balloonLaunch = -90.0;
  static const balloonDelays = [
    Duration.zero,
    Duration(milliseconds: 70),
    Duration(milliseconds: 140),
  ];
  static const balloonSway = [
    (amplitude: 7.0, hertz: 0.55, phase: 0.0),
    (amplitude: 5.0, hertz: 0.65, phase: 1.9),
    (amplitude: 6.0, hertz: 0.5, phase: 3.6),
  ];

  /// Seconds for the sway to fall to about a third.
  static const balloonSwayCalm = 1.1;
  static const balloonLeanPerPoint = 0.6;
  static final expandCurve = SpringCurve(expand, expandDuration);
}

/// A spring as a [Curve], so `animateTo` moves match finger-driven ones.
class SpringCurve extends Curve {
  SpringCurve(SpringDescription spring, this.duration)
    : _simulation = SpringSimulation(spring, 0, 1, 0);

  final Duration duration;
  final SpringSimulation _simulation;

  @override
  double transformInternal(double t) => _simulation.x(
    t * duration.inMicroseconds / Duration.microsecondsPerSecond,
  );
}
