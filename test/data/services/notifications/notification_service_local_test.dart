import 'package:datebook/data/services/notifications/notification_service_local.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../../testing/fakes/fake_time_zone_service.dart';
import '../../../../testing/fakes/fixed_clock.dart';

const channel = MethodChannel('dexterous.com/flutter/local_notifications');

LocalDateTime at(int year, int month, int day, int hour, int minute) =>
    LocalDateTime(LocalDate(year, month, day), hour, minute);

Reminder reminder(int id, LocalDateTime fireAt) => Reminder(
  notificationId: id,
  fireAt: fireAt,
  title: 'January',
  body: 'Mum turns 60 on 10 January.',
  route: '/coming-up?month=2099-01',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(tz_data.initializeTimeZones);

  group('booking time', () {
    const nine = LocalDateTime(LocalDate(2027, 1, 25), 9, 0);
    const expectedUtc = {
      'Pacific/Kiritimati': '2027-01-24T19:00:00.000Z',
      'Pacific/Pago_Pago': '2027-01-25T20:00:00.000Z',
      'Asia/Kolkata': '2027-01-25T03:30:00.000Z',
      'Asia/Kathmandu': '2027-01-25T03:15:00.000Z',
      'America/New_York': '2027-01-25T14:00:00.000Z',
      'Europe/London': '2027-01-25T09:00:00.000Z',
      'America/Santiago': '2027-01-25T12:00:00.000Z',
      'Australia/Lord_Howe': '2027-01-24T22:00:00.000Z',
    };

    for (final MapEntry(key: zone, value: utc) in expectedUtc.entries) {
      test('09:00 on 25 January in $zone is $utc', () {
        final booked = bookingTime(nine, tz.getLocation(zone));

        expect(booked.toUtc().toIso8601String(), utc);
        expect((booked.day, booked.hour, booked.minute), (25, 9, 0));
      });
    }

    test('a skipped time books the first instant after it', () {
      final booked = bookingTime(
        at(2027, 3, 14, 2, 30),
        tz.getLocation('America/New_York'),
      );

      expect(booked.toUtc().toIso8601String(), '2027-03-14T07:00:00.000Z');
      expect((booked.hour, booked.minute), (3, 0));
    });

    test('a half-hour skip books the end of the gap', () {
      final booked = bookingTime(
        at(2027, 10, 3, 2, 15),
        tz.getLocation('Australia/Lord_Howe'),
      );

      expect((booked.day, booked.hour, booked.minute), (3, 2, 30));
    });

    test('a repeated time books the first of the two', () {
      final booked = bookingTime(
        at(2027, 10, 31, 1, 30),
        tz.getLocation('Europe/London'),
      );

      expect(booked.toUtc().toIso8601String(), '2027-10-31T00:30:00.000Z');
    });
  });

  group('replaceAll', () {
    late List<MethodCall> calls;
    late List<int> pending;
    Map<String, Object?>? launch;
    late FakeTimeZoneService zones;
    late NotificationServiceLocal service;

    setUp(() {
      calls = [];
      pending = [];
      launch = null;
      FlutterLocalNotificationsPlatform.instance =
          AndroidFlutterLocalNotificationsPlugin();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return switch (call.method) {
              'pendingNotificationRequests' => [
                for (final id in pending) {'id': id},
              ],
              'getNotificationAppLaunchDetails' => launch,
              'requestNotificationsPermission' => true,
              _ => null,
            };
          });
      zones = FakeTimeZoneService('Asia/Kolkata');
      service = NotificationServiceLocal(
        FlutterLocalNotificationsPlugin(),
        zones,
        FixedClock(DateTime(2098, 12, 1)),
      );
    });

    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    Iterable<Map<Object?, Object?>> scheduled() => calls
        .where((call) => call.method == 'zonedSchedule')
        .map((call) => call.arguments as Map<Object?, Object?>);

    test('FR-008 cancels stale reminders and books the plan', () async {
      pending = [1, 209901];

      final result = await service.replaceAll([
        reminder(209901, at(2098, 12, 25, 9, 0)),
        reminder(209902, at(2099, 1, 25, 9, 0)),
      ], channelName: 'Monthly digest');

      expect(result, isA<Ok<void>>());
      final cancelled = calls.where((call) => call.method == 'cancel');
      expect(
        [for (final call in cancelled) (call.arguments as Map)['id']],
        [1],
      );
      expect([for (final args in scheduled()) args['id']], [209901, 209902]);
    });

    test('FR-008 books in the zone the device is in now', () async {
      zones.zone = 'America/Los_Angeles';

      await service.replaceAll([
        reminder(209901, at(2099, 1, 25, 9, 0)),
      ], channelName: 'Monthly digest');

      final args = scheduled().single;
      expect(args['timeZoneName'], 'America/Los_Angeles');
      expect(args['scheduledDateTime'], '2099-01-25T09:00:00');
      expect(args['payload'], '/coming-up?month=2099-01');
    });

    test('FR-009 and FR-010 inexact alarms on one default channel', () async {
      await service.replaceAll([
        reminder(209901, at(2099, 1, 25, 9, 0)),
      ], channelName: 'Monthly digest');

      final android =
          scheduled().single['platformSpecifics']! as Map<Object?, Object?>;
      expect(android['scheduleMode'], 'inexactAllowWhileIdle');
      expect(android['channelId'], 'monthly_digest');
      expect(android['channelName'], 'Monthly digest');
      expect(android['importance'], Importance.defaultImportance.value);
    });

    test('a reminder already past in this zone is not booked', () async {
      await service.replaceAll([
        reminder(209811, at(2098, 11, 30, 9, 0)),
      ], channelName: 'Monthly digest');

      expect(scheduled(), isEmpty);
    });

    test('an unknown zone fails without booking anything', () async {
      zones.zone = 'Mars/Olympus_Mons';

      final result = await service.replaceAll([
        reminder(209901, at(2099, 1, 25, 9, 0)),
      ], channelName: 'Monthly digest');

      expect(result, isA<Err<void>>());
      expect(scheduled(), isEmpty);
    });

    test('FR-012 initialising never asks for permission', () async {
      FlutterLocalNotificationsPlatform.instance =
          IOSFlutterLocalNotificationsPlugin();
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await service.initialize(onTap: (_) {});

      final args =
          calls.singleWhere((call) => call.method == 'initialize').arguments
              as Map<Object?, Object?>;
      expect(args['requestAlertPermission'], isFalse);
      expect(args['requestSoundPermission'], isFalse);
      expect(args['requestBadgePermission'], isFalse);
    });

    test('S7.2 the route of the notification that opened the app', () async {
      launch = {
        'notificationLaunchedApp': true,
        'notificationResponse': {
          'notificationId': 209901,
          'notificationResponseType': 0,
          'payload': '/coming-up?month=2099-01',
        },
      };

      expect(await service.launchRoute(), '/coming-up?month=2099-01');
    });

    test('no route when the app was opened another way', () async {
      expect(await service.launchRoute(), isNull);

      launch = {'notificationLaunchedApp': false};
      expect(await service.launchRoute(), isNull);
    });

    test('asks Android for permission only when requested', () async {
      expect(await service.requestPermission(), isTrue);
      expect(
        calls.where((call) => call.method == 'requestNotificationsPermission'),
        hasLength(1),
      );
    });
  });
}
