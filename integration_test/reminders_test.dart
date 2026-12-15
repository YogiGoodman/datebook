import 'package:datebook/data/services/notifications/notification_service_local.dart';
import 'package:datebook/data/services/time_zone/time_zone_service.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/utils/clock.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Reminder reminder(int id, int year) => Reminder(
  notificationId: id,
  fireAt: LocalDateTime(LocalDate(year, 1, 25), 9, 0),
  title: 'January',
  body: 'Integration test reminder.',
  route: '/coming-up?month=$year-01',
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('S3.4 booking twice leaves exactly the plan pending', (_) async {
    final plugin = FlutterLocalNotificationsPlugin();
    final service = NotificationServiceLocal(
      plugin,
      const TimeZoneServiceLocal(),
      const SystemClock(),
    );
    await service.initialize(onTap: (_) {});
    expect(
      await service.requestPermission(),
      isTrue,
      reason: 'iOS drops every booking until notifications are allowed',
    );
    final plan = [reminder(209901, 2099), reminder(210001, 2100)];

    expect(
      await service.replaceAll(plan, channelName: 'Monthly digest'),
      isA<Ok<void>>(),
    );
    await service.replaceAll(plan.sublist(1), channelName: 'Monthly digest');
    await service.replaceAll(plan.sublist(1), channelName: 'Monthly digest');

    final pending = await plugin.pendingNotificationRequests();
    expect([for (final request in pending) request.id], [210001]);
    expect(pending.single.payload, '/coming-up?month=2100-01');

    await service.replaceAll([], channelName: 'Monthly digest');
    expect(await plugin.pendingNotificationRequests(), isEmpty);
  });
}
