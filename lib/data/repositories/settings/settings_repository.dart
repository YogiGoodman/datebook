import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/reminders/reminder_settings.dart';
import 'package:datebook/utils/result.dart';

/// Flags stored under [key], reading [fallback] until written.
enum SettingsFlag {
  pagingSeen('hint.pagingSeen'),
  notificationsExplained('notifications.explained'),

  /// The system prompt was requested at least once.
  notificationsAsked('notifications.asked'),

  /// New cards start with the day-before nudge on (C11, A34).
  dayBeforeByDefault('reminders.dayBeforeByDefault', fallback: true);

  const SettingsFlag(this.key, {this.fallback = false});

  final String key;
  final bool fallback;
}

/// Missing or unreadable values read as their defaults.
abstract interface class SettingsRepository {
  Stream<ReminderSettings> watchReminderSettings();

  Future<ReminderSettings> loadReminderSettings();

  Future<Result<void>> saveReminderSettings(ReminderSettings settings);

  Future<bool> readFlag(SettingsFlag flag);

  Future<Result<void>> writeFlag(SettingsFlag flag, {required bool value});

  /// The day the balloons last rose, so they rise once a day (D131).
  Future<LocalDate?> readCelebratedOn();

  Future<Result<void>> writeCelebratedOn(LocalDate day);
}
