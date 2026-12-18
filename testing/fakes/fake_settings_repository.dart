import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/data/repositories/settings/settings_repository_drift.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/reminders/reminder_settings.dart';
import 'package:datebook/utils/result.dart';

import 'fake_library.dart';

final class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository(this._library);

  final FakeLibrary _library;

  @override
  Stream<ReminderSettings> watchReminderSettings() =>
      _library.watch(_reminderSettings);

  @override
  Future<ReminderSettings> loadReminderSettings() async => _reminderSettings();

  @override
  Future<Result<void>> saveReminderSettings(ReminderSettings settings) async {
    _library.settings
      ..['digest.enabled'] = '${settings.digestEnabled}'
      ..['digest.time'] = '${_two(settings.hour)}:${_two(settings.minute)}';
    _library.changed();
    return const Result.ok(null);
  }

  @override
  Future<bool> readFlag(SettingsFlag flag) async =>
      switch (_library.settings[flag.key]) {
        'true' => true,
        'false' => false,
        _ => flag.fallback,
      };

  @override
  Future<Result<void>> writeFlag(
    SettingsFlag flag, {
    required bool value,
  }) async {
    _library.settings[flag.key] = '$value';
    _library.changed();
    return const Result.ok(null);
  }

  @override
  Future<LocalDate?> readCelebratedOn() async =>
      SettingsRepositoryDrift.parseDay(
        _library.settings['celebration.lastDay'],
      );

  @override
  Future<Result<void>> writeCelebratedOn(LocalDate day) async {
    _library.settings['celebration.lastDay'] = '$day';
    _library.changed();
    return const Result.ok(null);
  }

  ReminderSettings _reminderSettings() {
    const defaults = ReminderSettings();
    final time = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$')
        .firstMatch(_library.settings['digest.time'] ?? '');
    return ReminderSettings(
      digestEnabled: switch (_library.settings['digest.enabled']) {
        'true' => true,
        'false' => false,
        _ => defaults.digestEnabled,
      },
      hour: time == null ? defaults.hour : int.parse(time[1]!),
      minute: time == null ? defaults.minute : int.parse(time[2]!),
    );
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}
