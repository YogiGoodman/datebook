import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/use_cases/turn_on_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_library.dart';
import '../../../testing/fakes/fake_notification_service.dart';
import '../../../testing/fakes/fake_settings_repository.dart';
import '../../../testing/fakes/fake_system_settings_service.dart';

void main() {
  late FakeLibrary library;
  late FakeNotificationService notifications;
  late FakeSystemSettingsService systemSettings;
  late int rebooks;
  late TurnOnNotifications turnOn;

  setUp(() {
    library = FakeLibrary();
    notifications = FakeNotificationService();
    systemSettings = FakeSystemSettingsService();
    rebooks = 0;
    turnOn = TurnOnNotifications(
      settings: FakeSettingsRepository(library),
      notifications: notifications,
      systemSettings: systemSettings,
      rebook: () async => rebooks++,
    );
  });

  group('009 S1.4', () {
    test('asks the first time, then opens the system page', () async {
      notifications.grant = false;

      expect(await turnOn(), isFalse);
      expect(notifications.permissionRequests, 1);
      expect(systemSettings.opened, 0);

      expect(await turnOn(), isFalse);
      expect(notifications.permissionRequests, 1);
      expect(systemSettings.opened, 1);
      expect(rebooks, 0);
    });

    test('allowed at the prompt, it rebooks at once', () async {
      expect(await turnOn(), isTrue);

      expect(rebooks, 1);
      expect(library.settings[SettingsFlag.notificationsAsked.key], 'true');
    });

    test('asked by the editor before, it opens the system page', () async {
      library.settings[SettingsFlag.notificationsAsked.key] = 'true';

      await turnOn();

      expect(notifications.permissionRequests, 0);
      expect(systemSettings.opened, 1);
    });
  });
}
