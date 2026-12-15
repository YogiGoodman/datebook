import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/utils/result.dart';

abstract interface class NotificationService {
  /// Never asks for permission (D32).
  Future<void> initialize({required void Function(String route) onTap});

  /// The route of the notification that opened the app, if one did.
  Future<String?> launchRoute();

  /// Whether notifications are allowed now, without asking.
  Future<bool> areAllowed();

  Future<bool> requestPermission();

  /// Makes the pending list exactly [reminders], in the device's current zone.
  Future<Result<void>> replaceAll(
    List<Reminder> reminders, {
    required String channelName,
  });
}
