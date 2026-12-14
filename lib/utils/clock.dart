/// The source of "now" (C4).
///
/// Code reads the time only through an injected [Clock], so tests can fix it.
/// This file is the only place in `lib/` allowed to call `DateTime.now()`.
abstract interface class Clock {
  /// The current local date and time.
  DateTime now();
}

/// The device clock.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
