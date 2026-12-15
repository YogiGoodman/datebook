import 'dart:async';

import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/use_cases/watch_today.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fixed_clock.dart';

void main() {
  late FixedClock clock;
  late StreamController<void> resumes;
  late List<LocalDate> seen;
  late StreamSubscription<LocalDate> subscription;

  Future<void> start(WidgetTester tester, DateTime at) async {
    clock = FixedClock(at);
    resumes = StreamController<void>.broadcast();
    seen = [];
    subscription = WatchToday(clock: clock)(resumes: resumes.stream)
        .listen(seen.add);
    await tester.pump();
  }

  void stop() {
    unawaited(subscription.cancel());
    unawaited(resumes.close());
  }

  testWidgets('emits today at once', (tester) async {
    await start(tester, DateTime(2026, 12, 14, 12));

    expect(seen, [const LocalDate(2026, 12, 14)]);
    stop();
  });

  testWidgets('S1.3 emits the new date at local midnight', (tester) async {
    await start(tester, DateTime(2026, 12, 31, 23, 30));

    clock.time = DateTime(2027);
    await tester.pump(const Duration(minutes: 30));

    expect(seen, [const LocalDate(2026, 12, 31), const LocalDate(2027, 1, 1)]);
    stop();
  });

  testWidgets('S1.3 nothing is emitted before midnight', (tester) async {
    await start(tester, DateTime(2026, 12, 31, 23, 30));

    await tester.pump(const Duration(minutes: 29));

    expect(seen, hasLength(1));
    stop();
  });

  testWidgets('S1.3 a resume on a new day emits it', (tester) async {
    await start(tester, DateTime(2026, 12, 14, 12));

    clock.time = DateTime(2026, 12, 20, 8);
    resumes.add(null);
    await tester.pump();

    expect(seen.last, const LocalDate(2026, 12, 20));
    stop();
  });

  testWidgets('a resume on the same day emits nothing', (tester) async {
    await start(tester, DateTime(2026, 12, 14, 12));

    clock.time = DateTime(2026, 12, 14, 18);
    resumes.add(null);
    await tester.pump();

    expect(seen, hasLength(1));
    stop();
  });

  testWidgets('a resume resets the midnight timer', (tester) async {
    await start(tester, DateTime(2026, 12, 14, 12));

    clock.time = DateTime(2026, 12, 20, 23);
    resumes.add(null);
    await tester.pump();
    clock.time = DateTime(2026, 12, 21);
    await tester.pump(const Duration(hours: 1));

    expect(seen.last, const LocalDate(2026, 12, 21));
    stop();
  });
}
