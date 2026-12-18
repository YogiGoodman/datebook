import 'package:datebook/data/database/app_database.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/reminders/reminder_settings.dart';
import 'package:datebook/utils/result.dart';
import 'package:drift/drift.dart';

const _digestEnabled = 'digest.enabled';
const _digestTime = 'digest.time';
const _celebratedOn = 'celebration.lastDay';

final class SettingsRepositoryDrift implements SettingsRepository {
  SettingsRepositoryDrift(this._db);

  final AppDatabase _db;

  @override
  Stream<ReminderSettings> watchReminderSettings() =>
      _reminderQuery().watch().map(_toReminderSettings);

  @override
  Future<ReminderSettings> loadReminderSettings() async =>
      _toReminderSettings(await _reminderQuery().get());

  @override
  Future<Result<void>> saveReminderSettings(ReminderSettings settings) {
    final hour = settings.hour.toString().padLeft(2, '0');
    final minute = settings.minute.toString().padLeft(2, '0');
    return Result.guard(
      () => _db.batch(
        (batch) => batch.insertAllOnConflictUpdate(_db.settings, [
          SettingsCompanion.insert(
            key: _digestEnabled,
            value: '${settings.digestEnabled}',
          ),
          SettingsCompanion.insert(key: _digestTime, value: '$hour:$minute'),
        ]),
      ),
    );
  }

  @override
  Future<bool> readFlag(SettingsFlag flag) async {
    final row = await (_db.select(
      _db.settings,
    )..where((setting) => setting.key.equals(flag.key))).getSingleOrNull();
    return _parseBool(row?.value) ?? flag.fallback;
  }

  @override
  Future<Result<void>> writeFlag(SettingsFlag flag, {required bool value}) =>
      Result.guard(
        () => _db
            .into(_db.settings)
            .insertOnConflictUpdate(
              SettingsCompanion.insert(key: flag.key, value: '$value'),
            ),
      );

  @override
  Future<LocalDate?> readCelebratedOn() async {
    final row = await (_db.select(
      _db.settings,
    )..where((setting) => setting.key.equals(_celebratedOn))).getSingleOrNull();
    return parseDay(row?.value);
  }

  @override
  Future<Result<void>> writeCelebratedOn(LocalDate day) => Result.guard(
    () => _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: _celebratedOn, value: '$day'),
        ),
  );

  SimpleSelectStatement<$SettingsTable, SettingRow> _reminderQuery() =>
      _db.select(_db.settings)
        ..where((setting) => setting.key.isIn([_digestEnabled, _digestTime]));

  static ReminderSettings _toReminderSettings(List<SettingRow> rows) {
    final values = {for (final row in rows) row.key: row.value};
    const defaults = ReminderSettings();
    final time = _parseTime(values[_digestTime]);
    return ReminderSettings(
      digestEnabled:
          _parseBool(values[_digestEnabled]) ?? defaults.digestEnabled,
      hour: time?.hour ?? defaults.hour,
      minute: time?.minute ?? defaults.minute,
    );
  }

  static bool? _parseBool(String? value) => switch (value) {
    'true' => true,
    'false' => false,
    _ => null,
  };

  static final _day = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// A day written as `LocalDate.toString` does, or null.
  static LocalDate? parseDay(String? value) {
    final match = value == null ? null : _day.firstMatch(value);
    if (match == null) return null;
    final (year, month, day) = (
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    return LocalDate(year, month, day);
  }

  static final _time = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

  static ({int hour, int minute})? _parseTime(String? value) {
    final match = value == null ? null : _time.firstMatch(value);
    if (match == null) return null;
    return (hour: int.parse(match[1]!), minute: int.parse(match[2]!));
  }
}
