import 'package:datebook/utils/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/fakes/fixed_clock.dart';

void main() {
  test('SystemClock returns the current local time', () {
    final before = DateTime.now();
    final now = const SystemClock().now();
    final after = DateTime.now();

    expect(now.isUtc, isFalse);
    expect(now.isBefore(before), isFalse);
    expect(now.isAfter(after), isFalse);
  });

  test('FixedClock returns the time it was given until changed', () {
    final clock = FixedClock(DateTime(2026, 12, 14, 9));

    expect(clock.now(), DateTime(2026, 12, 14, 9));

    clock.time = DateTime(2027, 1, 1);
    expect(clock.now(), DateTime(2027, 1, 1));
  });
}
