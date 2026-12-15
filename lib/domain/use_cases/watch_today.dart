import 'dart:async';

import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/utils/clock.dart';

/// Today's date while the app is open: now, at each local midnight, and after
/// a resume ([date and time guide](../../../docs/guides/date-and-time.md#when-the-day-changes-while-the-app-is-open)).
class WatchToday {
  WatchToday({required this._clock});

  final Clock _clock;

  /// Never emits the same date twice in a row.
  Stream<LocalDate> call({required Stream<void> resumes}) {
    late final StreamController<LocalDate> controller;
    StreamSubscription<void>? resumed;
    Timer? midnight;
    LocalDate? last;

    void check() {
      final now = _clock.now();
      final today = LocalDate.fromDateTime(now);
      if (today != last) {
        last = today;
        controller.add(today);
      }
      midnight?.cancel();
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      midnight = Timer(tomorrow.difference(now), check);
    }

    controller = StreamController<LocalDate>(
      onListen: () {
        check();
        resumed = resumes.listen((_) => check());
      },
      onCancel: () async {
        midnight?.cancel();
        await resumed?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }
}
