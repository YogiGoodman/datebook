import 'package:datebook/utils/clock.dart';

final class FixedClock implements Clock {
  FixedClock(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}
