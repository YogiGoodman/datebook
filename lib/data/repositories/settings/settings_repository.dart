import 'package:datebook/domain/reminders/reminder_settings.dart';
import 'package:datebook/utils/result.dart';

/// One-time hints, stored under [key] and false until written.
enum SettingsFlag {
  pagingSeen('hint.pagingSeen'),
  holdSeen('hint.holdSeen'),
  notificationsExplained('notifications.explained'),

  /// The system prompt was requested at least once.
  notificationsAsked('notifications.asked'),

  /// New cards start with the day-before nudge on (C11, A34).
  dayBeforeByDefault('reminders.dayBeforeByDefault');

  const SettingsFlag(this.key);

  final String key;
}

/// Missing or unreadable values read as their defaults.
abstract interface class SettingsRepository {
  Stream<ReminderSettings> watchReminderSettings();

  Future<ReminderSettings> loadReminderSettings();

  Future<Result<void>> saveReminderSettings(ReminderSettings settings);

  Future<bool> readFlag(SettingsFlag flag);

  Future<Result<void>> writeFlag(SettingsFlag flag, {required bool value});
}
