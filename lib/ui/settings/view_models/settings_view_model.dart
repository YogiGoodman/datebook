import 'dart:async';

import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/reminders/reminder_settings.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_view_model.freezed.dart';

@freezed
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({
    required ReminderSettings reminders,
    required bool notificationsAllowed,
    required String version,
  }) = _SettingsState;
}

final settingsViewModelProvider =
    AsyncNotifierProvider.autoDispose<SettingsViewModel, SettingsState>(
      SettingsViewModel.new,
    );

/// Every change is saved at once; rebooking follows the settings stream
/// (FR-002, spec 004 FR-011).
class SettingsViewModel extends AsyncNotifier<SettingsState> {
  @override
  Future<SettingsState> build() async {
    // Back from the system's settings, permission may have changed.
    final resumes = ref
        .watch(appResumesProvider)
        .listen((_) => unawaited(_readAllowed()));
    ref.onDispose(resumes.cancel);
    final reminders = await ref.watch(reminderSettingsProvider.future);
    return SettingsState(
      reminders: reminders,
      notificationsAllowed: await ref
          .read(notificationServiceProvider)
          .areAllowed(),
      version: await ref.watch(appVersionProvider.future),
    );
  }

  Future<Result<void>> digest({required bool on}) =>
      _save((settings) => settings.copyWith(digestEnabled: on));

  Future<Result<void>> time(int hour, int minute) =>
      _save((settings) => settings.copyWith(hour: hour, minute: minute));

  Future<void> turnOnNotifications() async {
    final allowed = await ref.read(turnOnNotificationsProvider)();
    if (allowed) await _readAllowed();
  }

  Future<Result<void>> _save(
    ReminderSettings Function(ReminderSettings) change,
  ) async {
    // From storage, so a change made before the last one shows is kept.
    final settings = ref.read(settingsRepositoryProvider);
    return settings.saveReminderSettings(
      change(await settings.loadReminderSettings()),
    );
  }

  Future<void> _readAllowed() async {
    final allowed = await ref.read(notificationServiceProvider).areAllowed();
    final current = state.value;
    if (current == null || !ref.mounted) return;
    state = AsyncData(current.copyWith(notificationsAllowed: allowed));
  }
}
