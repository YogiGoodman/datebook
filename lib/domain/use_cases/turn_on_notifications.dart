import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/data/services/notifications/notification_service.dart';
import 'package:datebook/data/services/system_settings/system_settings_service.dart';

/// Settings' Turn on notifications (spec 009 story 1.4): the system prompt
/// if Datebook has never asked, otherwise the system's notification page.
final class TurnOnNotifications {
  TurnOnNotifications({
    required this._settings,
    required this._notifications,
    required this._systemSettings,
    required this._rebook,
  });

  final SettingsRepository _settings;
  final NotificationService _notifications;
  final SystemSettingsService _systemSettings;
  final Future<void> Function() _rebook;

  /// Whether notifications are allowed afterwards. After the system page,
  /// the answer comes on resume.
  Future<bool> call() async {
    if (await _settings.readFlag(SettingsFlag.notificationsAsked)) {
      await _systemSettings.openNotificationSettings();
      return false;
    }
    await _settings.writeFlag(SettingsFlag.notificationsAsked, value: true);
    final allowed = await _notifications.requestPermission();
    if (allowed) await _rebook();
    return allowed;
  }
}
