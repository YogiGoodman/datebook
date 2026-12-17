import 'package:datebook/data/services/notifications/notification_service.dart';
import 'package:datebook/data/services/time_zone/time_zone_service.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/utils/clock.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// A skipped local time becomes the first instant after the gap, and a
/// repeated one the first of the two (date and time guide).
tz.TZDateTime bookingTime(LocalDateTime time, tz.Location zone) {
  final LocalDateTime(:date, :hour, :minute) = time;
  final naive = tz.TZDateTime(
    zone,
    date.year,
    date.month,
    date.day,
    hour,
    minute,
  );
  final period = zone.lookupTimeZone(naive.millisecondsSinceEpoch);
  if (naive.hour != hour || naive.minute != minute) {
    return tz.TZDateTime.fromMillisecondsSinceEpoch(zone, period.start);
  }
  final before = zone.lookupTimeZone(period.start - 1).timeZone.offset;
  final earlier =
      naive.millisecondsSinceEpoch -
      (before - period.timeZone.offset).inMilliseconds;
  if (earlier < period.start) {
    final first = tz.TZDateTime.fromMillisecondsSinceEpoch(zone, earlier);
    if (first.hour == hour && first.minute == minute) return first;
  }
  return naive;
}

final class NotificationServiceLocal implements NotificationService {
  NotificationServiceLocal(this._plugin, this._timeZones, this._clock);

  final FlutterLocalNotificationsPlugin _plugin;
  final TimeZoneService _timeZones;
  final Clock _clock;
  var _zonesLoaded = false;

  @override
  Future<void> initialize({required void Function(String route) onTap}) =>
      _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          if (response.payload case final route?) onTap(route);
        },
      );

  @override
  Future<String?> launchRoute() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  @override
  Future<bool> areAllowed() async {
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final allowed =
        (await ios?.checkPermissions())?.isEnabled ??
        await android?.areNotificationsEnabled();
    return allowed ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted =
        await ios?.requestPermissions(alert: true, badge: true, sound: true) ??
        await android?.requestNotificationsPermission();
    return granted ?? false;
  }

  @override
  Future<Result<void>> replaceAll(
    List<Reminder> reminders, {
    required String channelName,
  }) => Result.guard(() async {
    if (!_zonesLoaded) {
      tz_data.initializeTimeZones();
      _zonesLoaded = true;
    }
    final zone = tz.getLocation(await _timeZones.currentZone());
    final now = tz.TZDateTime.from(_clock.now(), zone);
    final planned = {for (final reminder in reminders) reminder.notificationId};
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (!planned.contains(pending.id)) await _plugin.cancel(id: pending.id);
    }
    final details = NotificationDetails(
      android: AndroidNotificationDetails('monthly_digest', channelName),
      iOS: const DarwinNotificationDetails(
        threadIdentifier: 'digest',
        interruptionLevel: InterruptionLevel.active,
      ),
    );
    for (final reminder in reminders) {
      final at = bookingTime(reminder.fireAt, zone);
      if (!at.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: reminder.notificationId,
        scheduledDate: at,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: reminder.title,
        body: reminder.body,
        payload: reminder.route,
      );
    }
  });
}
