import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Runs a light once round [child]'s edge, the first time each card shows
/// in front while the app is open; never with Reduce Motion (D127).
class TodayLoop extends StatefulWidget {
  const TodayLoop({
    required this.id,
    required this.color,
    required this.child,
    super.key,
  });

  final String id;
  final Color color;
  final Widget child;

  static final _played = <String>{};

  /// Forgets what has played, for tests.
  @visibleForTesting
  static void reset() => _played.clear();

  @override
  State<TodayLoop> createState() => _TodayLoopState();
}

class _TodayLoopState extends State<TodayLoop>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: AppMotion.todayLoop,
  );
  Timer? _wait;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) return;
    if (!TodayLoop._played.add(widget.id)) return;
    _wait = Timer(AppMotion.todayLoopDelay, () {
      if (mounted) unawaited(_run.forward());
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _LoopPainter(_run, widget.color),
      child: widget.child,
    );
  }
}

class _LoopPainter extends CustomPainter {
  _LoopPainter(this.run, this.color) : super(repaint: run);

  final Animation<double> run;
  final Color color;

  static const _slices = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final t = run.value;
    if (t == 0 || t == 1) return;
    final inset = AppSizes.todayLoopLine / 2;
    final edge = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(inset),
      AppRadii.card - Radius.circular(inset),
    );
    final metric = (Path()..addRRect(edge)).computeMetrics().first;
    final length = metric.length;
    final head = Curves.easeInOut.transform(t) * length;
    final tail = AppSizes.todayLoopLength * length;
    // Fades in and out so the light never starts or stops abruptly.
    final fade = math.sin(math.pi * t);
    for (var i = 0; i < _slices; i++) {
      final from = head - tail * (i + 1) / _slices;
      final to = head - tail * i / _slices;
      final strength = fade * (1 - i / _slices);
      final piece = _extract(metric, from, to, length);
      canvas
        ..drawPath(
          piece,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = AppSizes.todayLoopBand
            ..color = color.withValues(
              alpha: strength * AppDepth.todayLoopGlow,
            ),
        )
        ..drawPath(
          piece,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = AppSizes.todayLoopLine
            ..color = color.withValues(alpha: strength),
        );
    }
  }

  static Path _extract(PathMetric metric, double from, double to, double all) {
    if (from >= 0) return metric.extractPath(from, to);
    return metric.extractPath(all + from, all)
      ..addPath(metric.extractPath(0, math.max(0, to)), Offset.zero);
  }

  @override
  bool shouldRepaint(_LoopPainter old) => old.color != color;
}
