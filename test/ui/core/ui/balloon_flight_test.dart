import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/ui/celebration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('D131 balloon flight', () {
    test('each starts below the card and is not yet swaying', () {
      for (var i = 0; i < 3; i++) {
        final start = balloonFlight(i, 0);
        expect(start.dy, AppMotion.balloonRiseFrom);
      }
    });

    test('they leave one after another, not together', () {
      final early = [for (var i = 0; i < 3; i++) balloonFlight(i, 0.3).dy];
      expect(early[0], lessThan(early[1]));
      expect(early[1], lessThan(early[2]));
    });

    test('the rise slows as it arrives instead of stopping dead', () {
      double speed(double t) =>
          (balloonFlight(0, t).dy - balloonFlight(0, t + 0.05).dy) / 0.05;
      expect(speed(0.4), greaterThan(speed(1.2)));
      expect(speed(1.2), greaterThan(speed(2.2)));
    });

    test('the sway moves side to side and calms to still', () {
      final dxs = [for (var t = 0.0; t < 3; t += 0.05) balloonFlight(0, t).dx];
      expect(dxs.any((dx) => dx > 2), isTrue);
      expect(dxs.any((dx) => dx < -2), isTrue);
      final late = balloonFlight(0, 3.2);
      expect(late.dx.abs(), lessThan(0.5));
      expect(late.lean.abs(), lessThan(0.5));
    });

    test('every balloon is at most a few points off by the end', () {
      final end = AppMotion.balloonRise.inMicroseconds / 1e6;
      for (var i = 0; i < 3; i++) {
        final f = balloonFlight(i, end);
        expect(f.dy.abs(), lessThan(3));
        expect(f.dx.abs(), lessThan(0.5));
      }
    });
  });
}
