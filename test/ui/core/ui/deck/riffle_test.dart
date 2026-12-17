import 'package:datebook/ui/core/ui/deck/riffle.dart';
import 'package:flutter_test/flutter_test.dart';

const ms = Duration(milliseconds: 1);

void main() {
  group('RiffleTiming (FR-009)', () {
    test('a few cards keep the 55ms gap', () {
      final timing = RiffleTiming.forCards(3);

      expect(timing.gap, ms * 55);
      expect(timing.total, ms * (55 * 2 + 160));
    });

    test('the gap shrinks so eight cards take at most 450ms', () {
      final timing = RiffleTiming.forCards(8);

      expect(timing.gap, lessThan(ms * 55));
      expect(timing.total, lessThanOrEqualTo(ms * 450));
    });

    test('more than eight cards deal eight', () {
      expect(RiffleTiming.forCards(48).dealt, 8);
    });

    for (var n = 0; n <= 48; n++) {
      test('$n cards stay within 450ms', () {
        expect(RiffleTiming.forCards(n).total, lessThanOrEqualTo(ms * 450));
      });
    }

    test('one card turns for 160ms with no gap', () {
      final timing = RiffleTiming.forCards(1);

      expect(timing.gap, Duration.zero);
      expect(timing.total, ms * 160);
    });

    test(
      'each card turns from 95° to flat, starting one gap after the last',
      () {
        final timing = RiffleTiming.forCards(3);

        expect(timing.angle(0, Duration.zero), 95);
        expect(timing.angle(1, ms * 54), 95);
        expect(timing.angle(1, ms * 80), inExclusiveRange(0, 95));
        expect(timing.angle(1, ms * (55 + 160)), 0);
        expect(timing.angle(2, timing.total), 0);
      },
    );

    test('the turn eases out', () {
      final timing = RiffleTiming.forCards(1);

      expect(timing.angle(0, ms * 80), lessThan(95 / 2));
    });
  });

  group('riffleIndices', () {
    test('deals every card before the front, newest first', () {
      expect(riffleIndices(3), [2, 1, 0]);
    });

    test('deals the last seven and lands on the first', () {
      expect(riffleIndices(20), [19, 18, 17, 16, 15, 14, 13, 0]);
    });

    test('deals nothing from the first card', () {
      expect(riffleIndices(0), isEmpty);
    });
  });

  group('riffleOntoIndices', () {
    test('flips back through the cards after the target, onto it', () {
      expect(riffleOntoIndices(0, last: 19), [7, 6, 5, 4, 3, 2, 1, 0]);
    });

    test('near the end, flips forward through the cards before it', () {
      expect(riffleOntoIndices(18, last: 19), [11, 12, 13, 14, 15, 16, 17, 18]);
    });

    test('a short deck flips from the front and ends on the target', () {
      expect(riffleOntoIndices(2, last: 3), [0, 1, 2]);
    });

    test('one card flips nothing', () {
      expect(riffleOntoIndices(0, last: 0), isEmpty);
    });
  });
}
