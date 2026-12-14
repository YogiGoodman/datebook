import 'package:datebook/domain/reminders/reminder.dart';

/// Writes reminder text in the device's language at booking time (A18).
abstract interface class ReminderCopy {
  String digestTitle(int year, int month);

  String digestBody(List<ReminderLine> lines, {required bool isLastDigest});

  String nudgeTitle();

  String nudgeBody(ReminderLine line);

  String channelName();
}
