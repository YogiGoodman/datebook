import 'package:datebook/utils/clock.dart';

/// A [Clock] that returns [time] until it is changed.
final class FixedClock implements Clock {
  FixedClock(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}
