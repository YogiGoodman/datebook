import 'package:datebook/data/services/notifications/notification_service.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/utils/result.dart';

final class FakeNotificationService implements NotificationService {
  final pending = <int, Reminder>{};
  var replaceCount = 0;
  var permissionRequests = 0;
  String? channelName;
  String? launch;
  Future<void>? gate;
  Object? failWith;
  void Function(String route)? onTap;

  @override
  Future<void> initialize({required void Function(String route) onTap}) async =>
      this.onTap = onTap;

  @override
  Future<String?> launchRoute() async => launch;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }

  @override
  Future<Result<void>> replaceAll(
    List<Reminder> reminders, {
    required String channelName,
  }) async {
    replaceCount++;
    await gate;
    if (failWith case final error?) return Result.err(error);
    this.channelName = channelName;
    pending
      ..clear()
      ..addAll({
        for (final reminder in reminders) reminder.notificationId: reminder,
      });
    return const Result.ok(null);
  }
}
