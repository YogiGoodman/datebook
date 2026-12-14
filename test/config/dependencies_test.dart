import 'package:datebook/config/dependencies.dart';
import 'package:datebook/utils/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/fakes/fixed_clock.dart';

void main() {
  test('the app clock is the system clock', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(clockProvider), isA<SystemClock>());
  });

  test('tests can replace the clock', () {
    final clock = FixedClock(DateTime(2026, 12, 14));
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    addTearDown(container.dispose);

    expect(container.read(clockProvider).now(), DateTime(2026, 12, 14));
  });
}
