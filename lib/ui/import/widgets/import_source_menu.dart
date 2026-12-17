import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/contract/calendar_reader.dart';
import 'package:datebook/domain/contract/contacts_reader.dart';
import 'package:datebook/domain/contract/device_access.dart';
import 'package:datebook/domain/contract/read_import_file.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/confirm.dart';
import 'package:datebook/ui/import/view_models/import_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Import's sources: an action sheet on iOS, a bottom sheet elsewhere (spec
/// 012, D86).
Future<void> chooseImportSource(BuildContext context, WidgetRef ref) async {
  final strings = AppLocalizations.of(context);
  final sources = [
    (ImportSource.file, strings.importFromFile, Icons.description_outlined),
    (
      ImportSource.calendar,
      strings.importFromCalendar,
      Icons.calendar_month_outlined,
    ),
    (
      ImportSource.contacts,
      strings.importFromContacts,
      Icons.contacts_outlined,
    ),
  ];
  final ImportSource? source;
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    source = await showCupertinoModalPopup<ImportSource>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        message: Text(strings.importSourcesLine),
        actions: [
          for (final (value, label, _) in sources)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(context).pop(value),
              child: Text(label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancelButton),
        ),
      ),
    );
  } else {
    source = await showModalBottomSheet<ImportSource>(
      context: context,
      useSafeArea: true,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.s,
            ),
            child: Text(
              strings.importSourcesLine,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final (value, label, icon) in sources)
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.of(context).pop(value),
            ),
          ListTile(
            title: Text(strings.cancelButton),
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
  if (!context.mounted) return;
  switch (source) {
    case ImportSource.contacts:
      await importContacts(context, ref);
    case ImportSource.calendar:
      await importCalendar(context, ref);
    case ImportSource.file:
      await importFile(context, ref);
    case null:
      break;
  }
}

/// Asks for Contacts only now (D32) and opens its preview (story 1). Once
/// declined, the system won't ask again, so the tap says where to turn
/// Contacts on.
Future<void> importContacts(BuildContext context, WidgetRef ref) async {
  final contacts = ref.read(contactsServiceProvider);
  final before = await contacts.access();
  final access = await contacts.request();
  ref.invalidate(contactsAccessProvider);
  if (!context.mounted) return;
  if (access != DeviceAccess.allowed) {
    if (before != DeviceAccess.declined) return;
    final strings = AppLocalizations.of(context);
    final open = await confirm(
      context,
      title: strings.contactsOffTitle,
      body: strings.contactsOffLine,
      cancelLabel: strings.cancelButton,
      confirmLabel: strings.openSettings,
    );
    if (open) await contacts.openSettings();
    return;
  }
  final today = await ref.read(todayProvider.future);
  final preview = readContacts(await contacts.read(), today: today);
  if (!context.mounted) return;
  unawaited(
    context.push(
      Routes.importPreview,
      extra: (source: ImportSource.contacts, preview: preview),
    ),
  );
}

/// Asks for Calendar only now (D32), then offers the calendars to choose
/// from, leaving out Birthdays, which Contacts covers (story 3).
Future<void> importCalendar(BuildContext context, WidgetRef ref) async {
  final calendar = ref.read(calendarServiceProvider);
  final before = await calendar.access();
  final access = await calendar.request();
  if (!context.mounted) return;
  if (access != DeviceAccess.allowed) {
    if (before != DeviceAccess.declined) return;
    final strings = AppLocalizations.of(context);
    final open = await confirm(
      context,
      title: strings.calendarOffTitle,
      body: strings.calendarOffLine,
      cancelLabel: strings.cancelButton,
      confirmLabel: strings.openSettings,
    );
    if (open) await calendar.openSettings();
    return;
  }
  final calendars = [
    for (final c in await calendar.calendars())
      if (!isBirthdaysCalendar(c)) c,
  ];
  if (!context.mounted) return;
  unawaited(context.push(Routes.importCalendars, extra: calendars));
}

/// Picks a file and opens its preview (story 2.1).
Future<void> importFile(BuildContext context, WidgetRef ref) async {
  final picked = await ref.read(filePickServiceProvider).pick();
  if (picked == null || !context.mounted) return;
  await showFilePreview(context, ref, picked);
}

/// Reads [file] and opens its preview over the screen that's showing.
Future<void> showFilePreview(
  BuildContext context,
  WidgetRef ref,
  PickedFile file,
) async {
  final dayFirst = CardWords.of(context).dayFirst;
  final today = await ref.read(todayProvider.future);
  if (!context.mounted) return;
  final preview = readImportFile(
    file.name,
    file.bytes,
    today: today,
    dayFirst: dayFirst,
  );
  unawaited(
    context.push(
      Routes.importPreview,
      extra: (source: ImportSource.file, preview: preview),
    ),
  );
}
