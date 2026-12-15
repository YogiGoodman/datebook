import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/use_cases/explain_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_library.dart';
import '../../../testing/fakes/fake_notification_service.dart';
import '../../../testing/fakes/fake_settings_repository.dart';

void main() {
  late FakeLibrary library;
  late FakeNotificationService notifications;
  late int rebooks;
  late ExplainNotifications explain;

  setUp(() {
    library = FakeLibrary();
    notifications = FakeNotificationService();
    rebooks = 0;
    explain = ExplainNotifications(
      settings: FakeSettingsRepository(library),
      notifications: notifications,
      rebook: () async => rebooks++,
    );
  });

  test(
    'S4.1 due once notifications are neither explained nor allowed',
    () async {
      expect(await explain.isDue(), isTrue);

      notifications.allowed = true;
      expect(await explain.isDue(), isFalse);
    },
  );

  test('S4.1 and S4.2 Turn on asks, then rebooks at once', () async {
    await explain.answer(turnOn: true);

    expect(notifications.permissionRequests, 1);
    expect(rebooks, 1);
    expect(library.settings[SettingsFlag.notificationsExplained.key], 'true');
    expect(library.settings[SettingsFlag.notificationsAsked.key], 'true');
  });

  test('spec 009: Not now leaves the system prompt unasked', () async {
    await explain.answer(turnOn: false);

    expect(library.settings[SettingsFlag.notificationsAsked.key], isNull);
  });

  test('S4.3 declining in the system prompt books nothing', () async {
    notifications.grant = false;

    await explain.answer(turnOn: true);

    expect(rebooks, 0);
    expect(await explain.isDue(), isFalse);
  });

  test('S4.3 Not now never asks and is never due again', () async {
    await explain.answer(turnOn: false);

    expect(notifications.permissionRequests, 0);
    expect(await explain.isDue(), isFalse);
  });
}
