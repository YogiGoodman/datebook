import 'dart:math' as math;

import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// When each dealt card turns back in, newest first (D65, FR-009).
@immutable
final class RiffleTiming {
  const RiffleTiming._(this.dealt, this.gap);

  /// For [dealt] cards, at most 8; the gap shrinks so [total] ≤ 450ms.
  factory RiffleTiming.forCards(int dealt) {
    final n = dealt.clamp(0, AppSizes.riffleMaxCards);
    if (n <= 1) return RiffleTiming._(n, Duration.zero);
    final fits = (AppMotion.riffleMax - AppMotion.riffleCard) ~/ (n - 1);
    return RiffleTiming._(
      n,
      fits < AppMotion.riffleGap ? fits : AppMotion.riffleGap,
    );
  }

  final int dealt;
  final Duration gap;

  Duration get total =>
      dealt == 0 ? Duration.zero : gap * (dealt - 1) + AppMotion.riffleCard;

  /// Angle in degrees, 95 to 0, of dealt card [k] (0 is the newest) at
  /// [elapsed].
  double angle(int k, Duration elapsed) {
    final since = elapsed - gap * k;
    final t = (since.inMicroseconds / AppMotion.riffleCard.inMicroseconds)
        .clamp(0.0, 1.0);
    return AppMotion.riffleTurnDegrees *
        (1 - AppMotion.riffleCurve.transform(t));
  }
}

/// The pages a riffle from [front] deals, newest first, ending on the first
/// card whatever the cap leaves out.
List<int> riffleIndices(int front) {
  final n = front.clamp(0, AppSizes.riffleMaxCards);
  return [for (var k = 0; k < n; k++) k == n - 1 ? 0 : front - 1 - k];
}

/// The dealt cards turning in from their left edges over the front card.
class RiffleOverlay extends StatelessWidget {
  const RiffleOverlay({
    required this.animation,
    required this.timing,
    required this.cards,
    super.key,
  });

  /// Runs from 0 to 1 over [RiffleTiming.total].
  final Animation<double> animation;
  final RiffleTiming timing;

  /// In dealing order: the first turns in first and is drawn lowest.
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final elapsed = timing.total * animation.value;
      return Stack(
        fit: StackFit.expand,
        children: [
          for (var k = 0; k < cards.length; k++)
            if (timing.angle(k, elapsed) case final degrees when degrees < 90)
              Transform(
                alignment: Alignment.centerLeft,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, AppMotion.rifflePerspective)
                  ..rotateY(-degrees * math.pi / 180),
                child: cards[k],
              ),
        ],
      );
    },
  );
}
