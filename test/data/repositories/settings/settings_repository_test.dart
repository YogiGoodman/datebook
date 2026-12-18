import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/reminders/reminder_settings.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../repositories.dart';

void main() {
  for (final MapEntry(key: name, value: open) in implementations.entries) {
    group(name, () {
      late Repositories repos;
      late SettingsRepository settings;

      setUp(() {
        repos = open();
        settings = repos.settings;
      });
      tearDown(() => repos.close());

      test('S6.1 with nothing stored the digest is on at 09:00', () async {
        final stored = await settings.loadReminderSettings();

        expect(stored, const ReminderSettings());
        expect(
          (stored.digestEnabled, stored.hour, stored.minute),
          (true, 9, 0),
        );
      });

      test('S6.2 unreadable values read as their defaults', () async {
        await repos.writeRawSetting('digest.enabled', 'yes');
        await repos.writeRawSetting('digest.time', '9am');
        await repos.writeRawSetting(SettingsFlag.pagingSeen.key, '1');

        expect(await settings.loadReminderSettings(), const ReminderSettings());
        expect(await settings.readFlag(SettingsFlag.pagingSeen), isFalse);
      });

      test('A34 the day-before nudge is on until turned off', () async {
        expect(
          await settings.readFlag(SettingsFlag.dayBeforeByDefault),
          isTrue,
        );

        await settings.writeFlag(SettingsFlag.dayBeforeByDefault, value: false);

        expect(
          await settings.readFlag(SettingsFlag.dayBeforeByDefault),
          isFalse,
        );
      });

      test('a time out of range reads as the default', () async {
        await repos.writeRawSetting('digest.time', '24:00');

        expect((await settings.loadReminderSettings()).hour, 9);
      });

      test('saved reminder settings are watched back', () async {
        const evening = ReminderSettings(
          digestEnabled: false,
          hour: 19,
          minute: 5,
        );

        expect(await settings.saveReminderSettings(evening), isA<Ok<void>>());

        expect(await settings.watchReminderSettings().first, evening);
      });

      test('flags read their fallback until written', () async {
        for (final flag in SettingsFlag.values) {
          expect(await settings.readFlag(flag), flag.fallback);
        }

        expect(
          await settings.writeFlag(
            SettingsFlag.notificationsExplained,
            value: true,
          ),
          isA<Ok<void>>(),
        );

        expect(
          await settings.readFlag(SettingsFlag.notificationsExplained),
          isTrue,
        );
        expect(await settings.readFlag(SettingsFlag.pagingSeen), isFalse);
      });

      test('D131 the balloons\' day reads back once written', () async {
        expect(await settings.readCelebratedOn(), isNull);

        expect(
          await settings.writeCelebratedOn(const LocalDate(2026, 12, 18)),
          isA<Ok<void>>(),
        );

        expect(
          await settings.readCelebratedOn(),
          const LocalDate(2026, 12, 18),
        );
      });

      test('D131 an unreadable day reads as none', () async {
        for (final value in ['yesterday', '2026-13-01', '2026-12-32']) {
          await repos.writeRawSetting('celebration.lastDay', value);

          expect(await settings.readCelebratedOn(), isNull, reason: value);
        }
      });
    });
  }
}
