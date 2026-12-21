import 'dart:math' as math;

import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// What a birthday or an anniversary celebrates with on the day (D131).
enum CelebrationShape { round, heart }

/// Asks every drawing of one card's balloons to play their rise again.
/// Coming up draws each card twice, a visible copy and an invisible one
/// that takes the taps, so a tap has to reach both (D131).
class BalloonReplay extends ChangeNotifier {
  void play() => notifyListeners();
}

/// "Today" in a pill of the card's ink, after a sparkle or a heart (D131).
class TodayPill extends StatelessWidget {
  const TodayPill({
    required this.label,
    required this.fill,
    required this.ink,
    required this.shape,
    this.replays = false,
    super.key,
  });

  final String label;

  /// A tap replays the card's balloons (D131).
  final bool replays;

  /// The card's fill, drawn as the pill's text.
  final Color fill;

  /// The card's ink, drawn as the pill.
  final Color ink;
  final CelebrationShape shape;

  @override
  Widget build(BuildContext context) {
    final pill = _pill(context);
    if (!replays) return pill;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => CardBalloons.replay(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTarget),
        child: Align(alignment: AlignmentDirectional.centerStart, child: pill),
      ),
    );
  }

  Widget _pill(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(color: ink, shape: const StadiumBorder()),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.todayPillHeight),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSizes.todayPillStart,
            end: AppSizes.todayPillEnd,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: const Size.square(AppSizes.todayPillIcon),
                painter: _PillIconPainter(shape: shape, color: fill),
              ),
              const SizedBox(width: AppSizes.todayPillGap),
              Flexible(
                child: Text(
                  label,
                  style: AppText.of(context).cardDetail.copyWith(color: fill),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three balloons behind [child] that rise once from the card's bottom
/// edge when [rise] is set, then rest in the top trailing corner; a tap on
/// them, or on the Today pill, plays the rise again (D131).
class CardBalloons extends StatefulWidget {
  const CardBalloons({
    required this.colors,
    required this.ink,
    required this.shape,
    required this.child,
    this.rise = false,
    this.onRise,
    this.replays,
    super.key,
  });

  final List<Color> colors;
  final Color ink;
  final CelebrationShape shape;
  final Widget child;
  final bool rise;

  /// Called once, as the rise starts.
  final VoidCallback? onRise;

  /// Shared by every drawing of the same card; without it a tap replays
  /// only these balloons.
  final BalloonReplay? replays;

  /// Plays the rise again for the balloons around [context], if any.
  static void replay(BuildContext context) =>
      context.findAncestorStateOfType<_CardBalloonsState>()?._tapped();

  @override
  State<CardBalloons> createState() => _CardBalloonsState();
}

class _CardBalloonsState extends State<CardBalloons>
    with TickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.balloonRise,
    value: 1,
  );
  bool _risen = false;

  /// With Reduce Motion a replay cross-fades the balloons in instead (D23).
  late final _fade = AnimationController(
    vsync: this,
    duration: AppMotion.circleFade,
    value: 1,
  );
  late final _lifecycle = AppLifecycleListener(onResume: _maybeRise);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _waitOrRest();
    _maybeRise();
  }

  @override
  void didUpdateWidget(CardBalloons old) {
    super.didUpdateWidget(old);
    if (old.replays != widget.replays) {
      old.replays?.removeListener(_play);
      widget.replays?.addListener(_play);
    }
    _waitOrRest();
    _maybeRise();
  }

  /// Balloons yet to rise wait at the bottom edge where the rise starts,
  /// so a drawing that can't rise yet doesn't show them at rest first.
  void _waitOrRest() {
    if (_controller.isAnimating) return;
    final waiting =
        widget.rise && !_risen && !MediaQuery.disableAnimationsOf(context);
    _controller.value = waiting ? 0 : 1;
  }

  void _tapped() {
    final replays = widget.replays;
    if (replays == null) {
      _play();
    } else {
      replays.play();
    }
  }

  /// The day's rise waits until the card can be seen: the app in front
  /// and no screen or sheet over Coming up, nor one still leaving, so it
  /// isn't spent unseen or cut short as the card lands from its detail.
  void _maybeRise() {
    if (_risen || !widget.rise || !mounted) return;
    // With Reduce Motion the balloons are simply in place (D23).
    if (MediaQuery.disableAnimationsOf(context)) return;
    final appInFront =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    // A card flying back from its detail draws in its navigator's overlay,
    // outside its route; it lands as a new drawing that rises.
    final route = ModalRoute.of(context);
    final onItsScreen =
        route != null && route.navigator == Navigator.maybeOf(context);
    _watchCover(route);
    final uncovered = _cover?.isDismissed ?? true;
    if (!appInFront || !onItsScreen || !route.isCurrent || !uncovered) {
      return;
    }
    _risen = true;
    // Reported after the frame, as it may change state that builds this.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onRise?.call();
    });
    _controller.forward(from: 0);
  }

  /// The screen over this card's route, as it comes and goes.
  Animation<double>? _cover;

  void _watchCover(ModalRoute<Object?>? route) {
    final cover = route?.secondaryAnimation;
    if (cover == _cover) return;
    _cover?.removeStatusListener(_onCover);
    _cover = cover?..addStatusListener(_onCover);
  }

  void _onCover(AnimationStatus status) {
    if (status.isDismissed) _maybeRise();
  }

  void _play() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _fade.forward(from: 0);
    } else {
      _controller.forward(from: 0);
    }
  }

  /// A touch during the rise puts the balloons at rest.
  void _settle(PointerDownEvent _) {
    if (_controller.isAnimating) _controller.value = 1;
  }

  @override
  void initState() {
    super.initState();
    _lifecycle;
    widget.replays?.addListener(_play);
  }

  @override
  void dispose() {
    widget.replays?.removeListener(_play);
    _cover?.removeStatusListener(_onCover);
    _lifecycle.dispose();
    _controller.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Listener(
      onPointerDown: _settle,
      behavior: HitTestBehavior.translucent,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _BalloonsPainter(
                    progress: _controller,
                    fade: _fade,
                    colors: widget.colors,
                    ink: widget.ink,
                    shape: widget.shape,
                    highContrast: highContrast,
                    rtl: rtl,
                  ),
                ),
              ),
            ),
          ),
          widget.child,
          // Above the content, over the resting balloons' bodies only.
          PositionedDirectional(
            top: AppSizes.balloonsTop + _bodies.top * _scale,
            end: AppSizes.balloonsEnd + (_board.width - _bodies.right) * _scale,
            width: _bodies.width * _scale,
            height: _bodies.height * _scale,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _tapped,
            ),
          ),
        ],
      ),
    );
  }
}

/// The balloons drawn on a 72 × 140 board, scaled to their tokens:
/// centre x, centre y, half width, half height.
const _board = Size(72, 140);
const _balloons = [
  (24.0, 24.0, 15.0, 18.0),
  (50.0, 38.0, 13.0, 16.0),
  (30.0, 62.0, 10.5, 12.5),
];
const _stringsMeet = Offset(36, 136);
const _scale = AppSizes.balloonsWidth / 72;

/// Where one balloon is, [seconds] into the rise: how far below its place
/// (a spring, so it eases off as it arrives), how far to the side (a sway
/// that calms), and its lean, which follows the sway (D131).
({double dx, double dy, double lean}) balloonFlight(int index, double seconds) {
  final delay = AppMotion.balloonDelays[index % AppMotion.balloonDelays.length];
  final t = math.max(0, seconds - delay.inMicroseconds / 1e6).toDouble();
  final rise = SpringSimulation(
    AppMotion.balloonSpring,
    AppMotion.balloonRiseFrom,
    0,
    AppMotion.balloonLaunch,
  );
  final sway = AppMotion.balloonSway[index % AppMotion.balloonSway.length];
  final calm = math.exp(-t / AppMotion.balloonSwayCalm);
  final dx =
      sway.amplitude *
      calm *
      math.sin(2 * math.pi * sway.hertz * t + sway.phase);
  return (dx: dx, dy: rise.x(t), lean: dx * AppMotion.balloonLeanPerPoint);
}

class _BalloonsPainter extends CustomPainter {
  _BalloonsPainter({
    required this.progress,
    required this.fade,
    required this.colors,
    required this.ink,
    required this.shape,
    required this.highContrast,
    required this.rtl,
  }) : super(repaint: Listenable.merge([progress, fade]));

  final Animation<double> progress;
  final Animation<double> fade;
  final List<Color> colors;
  final Color ink;
  final CelebrationShape shape;
  final bool highContrast;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final shown = fade.value;
    if (shown == 0) return;
    // At rest when the rise is over, whatever the spring's last few tenths.
    final seconds = progress.value >= 1
        ? double.infinity
        : progress.value * AppMotion.balloonRise.inMicroseconds / 1e6;
    final flights = [
      for (var i = 0; i < _balloons.length; i++)
        seconds.isInfinite
            ? (dx: 0.0, dy: 0.0, lean: 0.0)
            : balloonFlight(i, seconds),
    ];
    // The card draws no clipping layer (spec 005 FR-008); the painter keeps
    // its own drawing inside the card's corners instead.
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, AppRadii.card))
      ..translate(
        rtl
            ? AppSizes.balloonsEnd
            : size.width - AppSizes.balloonsEnd - AppSizes.balloonsWidth,
        AppSizes.balloonsTop,
      )
      ..scale(_scale);

    // The strings gather under the balloon that lags most, so they trail.
    final gather = _stringsMeet.translate(
      flights.map((f) => f.dx).reduce((a, b) => a + b) / flights.length,
      flights.map((f) => f.dy).reduce(math.max),
    );
    final string = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.balloonString / _scale
      ..color = ink.withValues(
        alpha: (highContrast ? 1 : AppColors.balloonStringAlpha) * shown,
      );
    for (final (index, (cx, cy, _, ry)) in _balloons.indexed) {
      final f = flights[index];
      final knot = Offset(cx + f.dx, cy + ry + f.dy + 2);
      canvas.drawPath(
        Path()
          ..moveTo(knot.dx, knot.dy)
          ..cubicTo(
            knot.dx - f.dx * 1.5,
            knot.dy + 28,
            gather.dx,
            gather.dy - 34,
            gather.dx,
            gather.dy,
          ),
        string,
      );
    }

    for (final (index, (cx, cy, rx, ry)) in _balloons.indexed) {
      final f = flights[index];
      final colour = colors[index % colors.length];
      final centre = Offset(cx + f.dx, cy + f.dy);
      final bounds = Rect.fromCenter(
        center: centre,
        width: rx * 2,
        height: ry * 2,
      );
      final body = Paint()
        ..color = colour.withValues(alpha: colour.a * shown)
        ..shader = highContrast
            ? null
            : RadialGradient(
                center: const Alignment(-0.35, -0.45),
                radius: 0.95,
                colors: [
                  Color.lerp(
                    colour,
                    AppColors.balloonHighlight,
                    AppDepth.balloonShine,
                  )!,
                  colour,
                  Color.lerp(colour, AppColors.shade, AppDepth.balloonShade)!,
                ].map((c) => c.withValues(alpha: c.a * shown)).toList(),
                stops: const [0, 0.55, 1],
              ).createShader(bounds);
      canvas
        ..save()
        ..translate(centre.dx, centre.dy + ry)
        ..rotate(f.lean * math.pi / 180)
        ..translate(-centre.dx, -(centre.dy + ry))
        ..drawPath(switch (shape) {
          CelebrationShape.round => _teardrop(centre, rx, ry),
          CelebrationShape.heart => _heartBalloon(centre.dx, centre.dy, rx, ry),
        }, body)
        ..drawPath(
          Path()
            ..moveTo(centre.dx - 1.8, centre.dy + ry + 2.2)
            ..lineTo(centre.dx, centre.dy + ry - 0.6)
            ..lineTo(centre.dx + 1.8, centre.dy + ry + 2.2)
            ..close(),
          Paint()..color = colour.withValues(alpha: colour.a * shown),
        )
        ..restore();
    }
    canvas.restore();
  }

  /// A balloon fuller at the top than at the knot.
  static Path _teardrop(Offset c, double rx, double ry) => Path()
    ..moveTo(c.dx, c.dy - ry)
    ..cubicTo(
      c.dx + rx * 1.33,
      c.dy - ry * 0.98,
      c.dx + rx * 1.12,
      c.dy + ry * 0.72,
      c.dx,
      c.dy + ry,
    )
    ..cubicTo(
      c.dx - rx * 1.12,
      c.dy + ry * 0.72,
      c.dx - rx * 1.33,
      c.dy - ry * 0.98,
      c.dx,
      c.dy - ry,
    )
    ..close();

  /// A heart drawn on a 24 × 23 board, fitted to the balloon's box.
  static Path _heartBalloon(double cx, double cy, double rx, double ry) {
    Offset p(double x, double y) =>
        Offset(cx - rx + x * rx / 12, cy - ry + y * ry / 11.5);
    final points = [
      (p(12, 23), p(1, 16.4), p(1, 9.4)),
      (p(1, 5.6), p(3.8, 3), p(7, 3)),
      (p(9.2, 3), p(10.8, 4.2), p(12, 6)),
      (p(13.2, 4.2), p(14.8, 3), p(17, 3)),
      (p(20.2, 3), p(23, 5.6), p(23, 9.4)),
      (p(23, 16.4), p(12, 23), p(12, 23)),
    ];
    final start = p(12, 23);
    final path = Path()..moveTo(start.dx, start.dy);
    for (final (a, b, c) in points) {
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_BalloonsPainter old) =>
      old.progress != progress ||
      old.fade != fade ||
      old.shape != shape ||
      old.ink != ink ||
      old.highContrast != highContrast ||
      old.rtl != rtl ||
      !listEquals(old.colors, colors);
}

/// The balloons' bodies on the board, without their strings.
final _bodies = _balloons
    .map(
      (b) => Rect.fromLTRB(b.$1 - b.$3, b.$2 - b.$4, b.$1 + b.$3, b.$2 + b.$4),
    )
    .reduce((a, b) => a.expandToInclude(b));

class _PillIconPainter extends CustomPainter {
  const _PillIconPainter({required this.shape, required this.color});

  final CelebrationShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final path = switch (shape) {
      // A four-point sparkle.
      CelebrationShape.round =>
        Path()
          ..moveTo(12, 2)
          ..lineTo(14.2, 8.6)
          ..lineTo(21, 11)
          ..lineTo(14.2, 13.4)
          ..lineTo(12, 20)
          ..lineTo(9.8, 13.4)
          ..lineTo(3, 11)
          ..lineTo(9.8, 8.6)
          ..close(),
      CelebrationShape.heart =>
        Path()
          ..moveTo(12, 21)
          ..cubicTo(12, 21, 4.5, 16.4, 2.4, 11.8)
          ..cubicTo(1, 8.6, 3, 5, 6.6, 5)
          ..cubicTo(8.8, 5, 10.2, 6.2, 12, 8.2)
          ..cubicTo(13.8, 6.2, 15.2, 5, 17.4, 5)
          ..cubicTo(21, 5, 23, 8.6, 21.6, 11.8)
          ..cubicTo(19.5, 16.4, 12, 21, 12, 21)
          ..close(),
    };
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PillIconPainter old) =>
      old.shape != shape || old.color != color;
}
