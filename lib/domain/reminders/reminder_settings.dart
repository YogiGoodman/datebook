import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder_settings.freezed.dart';

/// Only [digestEnabled], [hour] and [minute] are stored; the rest are fixed
/// in v1.
@freezed
abstract class ReminderSettings with _$ReminderSettings {
  const factory ReminderSettings({
    @Default(true) bool digestEnabled,
    @Default(9) int hour,
    @Default(0) int minute,
    @Default(7) int leadDays,
    @Default(12) int horizonMonths,
    @Default(64) int maxPending,
  }) = _ReminderSettings;
}
