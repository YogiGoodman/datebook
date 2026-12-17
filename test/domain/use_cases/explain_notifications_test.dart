import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/use_cases/explain_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/builders/builders.dart';
import '../../../testing/fakes/fake_card_repository.dart';
import '../../../testing/fakes/fake_library.dart';
import '../../../testing/fakes/fake_notification_service.dart';
import '../../../testing/fakes/fake_settings_repository.dart';
import '../../../testing/fakes/fixed_clock.dart';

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
      cards: FakeCardRepository(library, FixedClock(DateTime(2027, 1, 1, 12))),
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
    await explain.answer(turnOn: true, dayBefore: false);

    expect(notifications.permissionRequests, 1);
    expect(rebooks, 1);
    expect(library.settings[SettingsFlag.notificationsExplained.key], 'true');
    expect(library.settings[SettingsFlag.notificationsAsked.key], 'true');
  });

  test('spec 009: Not now leaves the system prompt unasked', () async {
    await explain.answer(turnOn: false, dayBefore: false);

    expect(library.settings[SettingsFlag.notificationsAsked.key], isNull);
  });

  test('S4.3 declining in the system prompt books nothing', () async {
    notifications.grant = false;

    await explain.answer(turnOn: true, dayBefore: false);

    expect(rebooks, 0);
    expect(await explain.isDue(), isFalse);
  });

  test('S4.3 Not now never asks and is never due again', () async {
    await explain.answer(turnOn: false, dayBefore: false);

    expect(notifications.permissionRequests, 0);
    expect(await explain.isDue(), isFalse);
  });

  group('A34 the day-before nudge offered with the explanation', () {
    void add(String id, String person, OccasionKind kind) {
      library
        ..people[person] = aPerson(id: person, name: person)
        ..occasions[id] = anOccasion(id: id, kind: kind, month: 3, day: 2)
        ..occasionPeople[id] = [person];
    }

    test('kept on, it turns on for everyone but "In memory" days, and for '
        'new cards', () async {
      add('mum', 'Mum', OccasionKind.birthday);
      add('gran', 'Gran', OccasionKind.memorial);

      await explain.answer(turnOn: false, dayBefore: true);

      expect(library.people['Mum']!.remindDayBefore, isTrue);
      expect(library.people['Gran']!.remindDayBefore, isFalse);
      expect(library.settings[SettingsFlag.dayBeforeByDefault.key], 'true');
    });

    test('turned off, it turns off for the cards so far and new cards '
        'start without it', () async {
      add('mum', 'Mum', OccasionKind.birthday);
      library.people['Mum'] = library.people['Mum']!.copyWith(
        remindDayBefore: true,
      );

      await explain.answer(turnOn: true, dayBefore: false);

      expect(library.people['Mum']!.remindDayBefore, isFalse);
      expect(library.settings[SettingsFlag.dayBeforeByDefault.key], 'false');
    });
  });
}
