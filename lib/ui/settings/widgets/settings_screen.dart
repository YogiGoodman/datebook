import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/reminders/reminder_settings.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:datebook/ui/export/widgets/export_format_menu.dart';
import 'package:datebook/ui/import/widgets/import_source_menu.dart';
import 'package:datebook/ui/settings/view_models/settings_view_model.dart';
import 'package:datebook/ui/settings/widgets/time_field.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

abstract final class SettingsIcons {
  static const digest = (
    ios: CupertinoIcons.bell,
    android: Icons.notifications_outlined,
  );
  static const digestOff = (
    ios: CupertinoIcons.bell_slash,
    android: Icons.notifications_off_outlined,
  );
  static const time = (ios: CupertinoIcons.clock, android: Icons.schedule);
  static const import = (
    ios: CupertinoIcons.square_arrow_down,
    android: Icons.download_outlined,
  );
  static const export = (
    ios: CupertinoIcons.square_arrow_up,
    android: Icons.upload_outlined,
  );
  static const version = (
    ios: CupertinoIcons.info_circle,
    android: Icons.info_outline,
  );
  static const licences = (
    ios: CupertinoIcons.doc_text,
    android: Icons.description_outlined,
  );
}

/// The few things a person can change (spec 009), as a sheet: changes apply
/// at once, so there is only Close.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final state = ref.watch(settingsViewModelProvider).value;
    final viewModel = ref.read(settingsViewModelProvider.notifier);

    Future<void> saved(Future<Result<void>> save) async {
      if (await save case Err()) {
        if (!context.mounted) return;
        Note.of(context).show(strings.saveFailed, failed: true);
      }
    }

    return CupertinoUserInterfaceLevel(
      data: CupertinoUserInterfaceLevelData.elevated,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: FormColors.sheet(context),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  onClose: () => unawaited(Navigator.of(context).maybePop()),
                ),
                if (state != null)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.l,
                        AppSpacing.s,
                        AppSpacing.l,
                        AppSpacing.l,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _DigestGroup(
                            state: state,
                            onDigest: (on) =>
                                unawaited(saved(viewModel.digest(on: on))),
                            onTime: (time) => unawaited(
                              saved(viewModel.time(time.hour, time.minute)),
                            ),
                            onTurnOn: () =>
                                unawaited(viewModel.turnOnNotifications()),
                          ),
                          const SizedBox(height: AppSpacing.l),
                          FieldGroup(
                            children: [
                              NavRow(
                                icon: SettingsIcons.import,
                                title: strings.importRow,
                                chevron: true,
                                onTap: () =>
                                    unawaited(chooseImportSource(context, ref)),
                              ),
                              NavRow(
                                icon: SettingsIcons.export,
                                title: strings.exportRow,
                                chevron: true,
                                onTap: () =>
                                    unawaited(chooseExportFormat(context)),
                              ),
                            ],
                          ),
                          GroupFooter(strings.backupLine),
                          const SizedBox(height: AppSpacing.l),
                          FieldGroup(
                            children: [
                              NavRow(
                                icon: SettingsIcons.version,
                                title: strings.versionRow,
                                value: state.version,
                              ),
                              NavRow(
                                icon: SettingsIcons.licences,
                                title: strings.licencesRow,
                                chevron: true,
                                onTap: () => showLicensePage(
                                  context: context,
                                  applicationName: strings.appTitle,
                                  applicationVersion: state.version,
                                ),
                              ),
                            ],
                          ),
                          GroupFooter(strings.privacyLine),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The switch and its time, or, when the system has notifications off,
/// that state and the way to turn them on (story 1.4).
class _DigestGroup extends StatelessWidget {
  const _DigestGroup({
    required this.state,
    required this.onDigest,
    required this.onTime,
    required this.onTurnOn,
  });

  final SettingsState state;
  final ValueChanged<bool> onDigest;
  final ValueChanged<TimeOfDay> onTime;
  final VoidCallback onTurnOn;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    if (!state.notificationsAllowed) {
      return FieldGroup(
        children: [
          InfoRow(
            icon: SettingsIcons.digestOff,
            title: strings.digestOffTitle,
            line: strings.digestOffLine,
          ),
          ActionRow(
            label: strings.turnOnNotifications,
            onPressed: onTurnOn,
            underIcons: true,
          ),
        ],
      );
    }
    final ReminderSettings(:digestEnabled, :hour, :minute) = state.reminders;
    final time = TimeOfDay(hour: hour, minute: minute);
    return FieldGroup(
      children: [
        SwitchRow(
          icon: SettingsIcons.digest,
          title: strings.digestSwitch,
          subtitle: strings.digestLine,
          value: digestEnabled,
          onChanged: onDigest,
        ),
        if (digestEnabled)
          NavRow(
            icon: SettingsIcons.time,
            title: strings.digestTime,
            value: MaterialLocalizations.of(context).formatTimeOfDay(
              time,
              alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                context,
              ),
            ),
            onTap: () async {
              final picked = await pickTime(context, time);
              if (picked != null && picked != time) onTime(picked);
            },
          ),
      ],
    );
  }
}

/// Close and the title, centred between it and an empty space of the same
/// width, as the editor's bar (D96, D97).
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal:
            AppSpacing.m - (AppSizes.minTarget - AppSizes.barButton) / 2,
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppSizes.minTarget,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: BarCloseButton(
                label: strings.closeButton,
                onPressed: onClose,
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                strings.settingsTitle,
                textAlign: TextAlign.center,
                style: AppText.of(context).sheetTitle,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.minTarget),
        ],
      ),
    );
  }
}
