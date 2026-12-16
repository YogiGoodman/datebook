import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/data/services/notifications/notification_service.dart';

/// The one explanation before the system asks for notifications, after a
/// card is saved (spec 007 story 4, D32, D35).
final class ExplainNotifications {
  ExplainNotifications({
    required this._settings,
    required this._notifications,
    required this._rebook,
  });

  final SettingsRepository _settings;
  final NotificationService _notifications;
  final Future<void> Function() _rebook;

  /// Only once, and never when notifications are already allowed.
  Future<bool> isDue() async =>
      !await _settings.readFlag(SettingsFlag.notificationsExplained) &&
      !await _notifications.areAllowed();

  /// Turn on shows the system prompt and, if allowed, rebooks at once: iOS
  /// keeps nothing booked before permission. Either answer is final.
  Future<void> answer({required bool turnOn}) async {
    await _settings.writeFlag(SettingsFlag.notificationsExplained, value: true);
    if (!turnOn) return;
    await _settings.writeFlag(SettingsFlag.notificationsAsked, value: true);
    if (await _notifications.requestPermission()) await _rebook();
  }
}
