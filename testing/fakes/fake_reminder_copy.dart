import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/domain/reminders/reminder_copy.dart';

final class FakeReminderCopy implements ReminderCopy {
  @override
  String digestTitle(int year, int month) => '$year-$month';

  @override
  String digestBody(List<ReminderLine> lines, {required bool isLastDigest}) =>
      [for (final line in lines) line.names.join(' & ')].join(', ') +
      (isLastDigest ? ' (last)' : '');

  @override
  String nudgeTitle() => 'Tomorrow';

  @override
  String nudgeBody(ReminderLine line) => line.names.join(' & ');

  @override
  String channelName() => 'Monthly digest';
}
