import 'dart:math' as math;

import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// What a birthday or an anniversary celebrates with on the day (D131).
enum CelebrationShape { round, heart }

/// "Today" in a pill of the card's ink, after a sparkle or a heart (D131).
class TodayPill extends StatelessWidget {
  const TodayPill({
    required this.label,
    required this.fill,
    required this.ink,
    required this.shape,
    super.key,
  });

  final String label;

  /// The card's fill, drawn as the pill's text.
  final Color fill;

  /// The card's ink, drawn as the pill.
  final Color ink;
  final CelebrationShape shape;

  @override
  Widget build(BuildContext context) {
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

/// One striped candle standing on the date tile (D131).
class TileCandle extends StatelessWidget {
  const TileCandle({required this.stripes, super.key});

  final (Color, Color) stripes;

  static const height = AppSizes.flameHeight + AppSizes.candleHeight;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(AppSizes.flameWidth, height),
    painter: _CandlePainter(stripes),
  );
}

/// Three balloons behind [child] that rise once from the card's bottom
/// edge when [rise] is set, then rest in the top trailing corner (D131).
class CardBalloons extends StatefulWidget {
  const CardBalloons({
    required this.colors,
    required this.ink,
    required this.shape,
    required this.child,
    this.rise = false,
    this.onRise,
    super.key,
  });

  final List<Color> colors;
  final Color ink;
  final CelebrationShape shape;
  final Widget child;
  final bool rise;

  /// Called once, as the rise starts.
  final VoidCallback? onRise;

  @override
  State<CardBalloons> createState() => _CardBalloonsState();
}

class _CardBalloonsState extends State<CardBalloons>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.balloonRise,
    value: 1,
  );
  bool _risen = false;

  late final _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.balloonRiseCurve,
  );

  static final _lift = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: AppMotion.balloonRiseFrom,
        end: -AppMotion.balloonOvershoot,
      ),
      weight: AppMotion.balloonOvershootAt,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: -AppMotion.balloonOvershoot,
        end: AppMotion.balloonDip,
      ),
      weight: AppMotion.balloonDipAt - AppMotion.balloonOvershootAt,
    ),
    TweenSequenceItem(
      tween: Tween(begin: AppMotion.balloonDip, end: 0),
      weight: 1 - AppMotion.balloonDipAt,
    ),
  ]);

  static final _tilt = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: AppMotion.balloonTiltStartDegrees,
        end: -AppMotion.balloonTiltDegrees,
      ),
      weight: AppMotion.balloonOvershootAt,
    ),
    TweenSequenceItem(
      tween: Tween(begin: -AppMotion.balloonTiltDegrees, end: 1),
      weight: AppMotion.balloonDipAt - AppMotion.balloonOvershootAt,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1, end: 0),
      weight: 1 - AppMotion.balloonDipAt,
    ),
  ]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeRise();
  }

  @override
  void didUpdateWidget(CardBalloons old) {
    super.didUpdateWidget(old);
    _maybeRise();
  }

  void _maybeRise() {
    if (_risen || !widget.rise) return;
    _risen = true;
    // With Reduce Motion the balloons are simply in place (D23).
    if (MediaQuery.disableAnimationsOf(context)) return;
    // Reported after the frame, as it may change state that builds this.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onRise?.call();
    });
    _controller.forward(from: 0);
  }

  /// A touch during the rise puts the balloons at rest.
  void _settle(PointerDownEvent _) {
    if (_controller.isAnimating) _controller.value = 1;
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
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
                    progress: _curved,
                    lift: _lift,
                    tilt: _tilt,
                    colors: widget.colors,
                    ink: widget.ink,
                    shape: widget.shape,
                    highContrast: highContrast,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
              ),
            ),
          ),
          widget.child,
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

class _BalloonsPainter extends CustomPainter {
  _BalloonsPainter({
    required this.progress,
    required this.lift,
    required this.tilt,
    required this.colors,
    required this.ink,
    required this.shape,
    required this.highContrast,
    required this.rtl,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Animatable<double> lift;
  final Animatable<double> tilt;
  final List<Color> colors;
  final Color ink;
  final CelebrationShape shape;
  final bool highContrast;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    // The card draws no clipping layer (spec 005 FR-008); the painter keeps
    // its own drawing inside the card's corners instead.
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, AppRadii.card));
    final scale = AppSizes.balloonsWidth / _board.width;
    final left = rtl
        ? AppSizes.balloonsEnd
        : size.width - AppSizes.balloonsEnd - AppSizes.balloonsWidth;
    final pivot = _stringsMeet * scale;
    canvas
      ..translate(left, AppSizes.balloonsTop + lift.transform(t))
      ..translate(pivot.dx, pivot.dy)
      ..rotate(tilt.transform(t) * math.pi / 180)
      ..translate(-pivot.dx, -pivot.dy)
      ..scale(scale);

    final string = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.balloonString / scale
      ..color = highContrast
          ? ink
          : ink.withValues(alpha: AppColors.balloonStringAlpha);
    final highlight = Paint()
      ..color = AppColors.balloonHighlight.withValues(
        alpha: highContrast ? 0 : AppColors.balloonHighlightAlpha,
      );

    for (final (index, (cx, cy, rx, ry)) in _balloons.indexed) {
      final body = Paint()..color = colors[index % colors.length];
      final bottom = cy + ry;
      canvas.drawPath(
        Path()
          ..moveTo(cx, bottom + 3)
          ..cubicTo(
            cx - 6,
            bottom + 26,
            _stringsMeet.dx,
            108,
            _stringsMeet.dx,
            _stringsMeet.dy,
          ),
        string,
      );
      switch (shape) {
        case CelebrationShape.round:
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, cy),
              width: rx * 2,
              height: ry * 2,
            ),
            body,
          );
        case CelebrationShape.heart:
          canvas.drawPath(_heartBalloon(cx, cy, rx, ry), body);
      }
      canvas
        ..drawPath(
          Path()
            ..moveTo(cx - 2.5, bottom + 3)
            ..lineTo(cx, bottom - 1)
            ..lineTo(cx + 2.5, bottom + 3)
            ..close(),
          body,
        )
        ..save()
        ..translate(cx - rx * 0.38, cy - ry * 0.42)
        ..rotate(-20 * math.pi / 180)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: rx * 0.44,
            height: ry * 0.6,
          ),
          highlight,
        )
        ..restore();
    }
    canvas.restore();
  }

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
      old.shape != shape ||
      old.ink != ink ||
      old.highContrast != highContrast ||
      old.rtl != rtl ||
      !listEquals(old.colors, colors);
}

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

class _CandlePainter extends CustomPainter {
  const _CandlePainter(this.stripes);

  final (Color, Color) stripes;

  @override
  void paint(Canvas canvas, Size size) {
    // The flame, on a 12 × 16 board.
    canvas
      ..save()
      ..scale(size.width / AppSizes.flameWidth, 1)
      ..drawPath(
        Path()
          ..moveTo(6, 0)
          ..cubicTo(8, 4, 11, 6.5, 11, 10)
          ..arcToPoint(const Offset(1, 10), radius: const Radius.circular(5))
          ..cubicTo(1, 6.5, 4, 4, 6, 0)
          ..close(),
        Paint()..color = AppColors.flameOuter,
      )
      ..drawPath(
        Path()
          ..moveTo(6, 6)
          ..cubicTo(7, 8, 8.6, 9.2, 8.6, 11)
          ..arcToPoint(
            const Offset(3.4, 11),
            radius: const Radius.circular(2.6),
          )
          ..cubicTo(3.4, 9.2, 5, 8, 6, 6)
          ..close(),
        Paint()..color = AppColors.flameInner,
      )
      ..restore();

    final (accent, light) = stripes;
    final stick = RRect.fromRectAndCorners(
      Rect.fromLTWH(
        (size.width - AppSizes.candleWidth) / 2,
        AppSizes.flameHeight,
        AppSizes.candleWidth,
        AppSizes.candleHeight,
      ),
      topLeft: const Radius.circular(AppSizes.candleTop),
      topRight: const Radius.circular(AppSizes.candleTop),
    );
    canvas
      ..save()
      ..clipRRect(stick)
      ..drawRRect(stick, Paint()..color = light);
    final stripe = Paint()
      ..color = accent
      ..strokeWidth = AppSizes.candleStripe / math.sqrt2;
    const period = AppSizes.candleStripe * 2;
    final rect = stick.outerRect;
    for (var x = rect.left - rect.height; x < rect.right; x += period) {
      canvas.drawLine(
        Offset(x, rect.top),
        Offset(x + rect.height, rect.bottom),
        stripe,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CandlePainter old) => old.stripes != stripes;
}
