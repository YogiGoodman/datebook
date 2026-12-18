import 'dart:async';

import 'package:datebook/data/database/app_database.dart';
import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/data/repositories/card/card_repository_drift.dart';
import 'package:datebook/data/repositories/circle/circle_repository.dart';
import 'package:datebook/data/repositories/circle/circle_repository_drift.dart';
import 'package:datebook/data/repositories/photos/photo_repository.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/data/repositories/settings/settings_repository_drift.dart';
import 'package:datebook/data/services/app_info/app_info_service.dart';
import 'package:datebook/data/services/calendar/calendar_service.dart';
import 'package:datebook/data/services/contacts/contacts_service.dart';
import 'package:datebook/data/services/files/file_pick_service.dart';
import 'package:datebook/data/services/files/opened_file_service.dart';
import 'package:datebook/data/services/notifications/notification_service.dart';
import 'package:datebook/data/services/notifications/notification_service_local.dart';
import 'package:datebook/data/services/phone/phone_service.dart';
import 'package:datebook/data/services/photos/photo_picker.dart';
import 'package:datebook/data/services/share/share_service.dart';
import 'package:datebook/data/services/system_settings/system_settings_service.dart';
import 'package:datebook/data/services/system_settings/system_settings_service_local.dart';
import 'package:datebook/data/services/time_zone/time_zone_service.dart';
import 'package:datebook/domain/contract/device_access.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/reminders/reminder_copy.dart';
import 'package:datebook/domain/use_cases/delete_card.dart';
import 'package:datebook/domain/use_cases/explain_notifications.dart';
import 'package:datebook/domain/use_cases/rebook_reminders.dart';
import 'package:datebook/domain/use_cases/turn_on_notifications.dart';
import 'package:datebook/domain/use_cases/watch_today.dart';
import 'package:datebook/routing/router.dart';
import 'package:datebook/ui/core/localization/reminder_copy_l10n.dart';
import 'package:datebook/utils/clock.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Fires each time the app comes back to the foreground.
final appResumesProvider = Provider<Stream<void>>((ref) {
  final resumes = StreamController<void>.broadcast();
  final listener = AppLifecycleListener(onResume: () => resumes.add(null));
  ref.onDispose(() {
    listener.dispose();
    unawaited(resumes.close());
  });
  return resumes.stream;
});

final watchTodayProvider = Provider<WatchToday>(
  (ref) => WatchToday(clock: ref.watch(clockProvider)),
);

final todayProvider = StreamProvider<LocalDate>(
  (ref) =>
      ref.watch(watchTodayProvider)(resumes: ref.watch(appResumesProvider)),
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onDevice();
  ref.onDispose(db.close);
  return db;
});

final cardRepositoryProvider = Provider<CardRepository>(
  (ref) => CardRepositoryDrift(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

final circleRepositoryProvider = Provider<CircleRepository>(
  (ref) => CircleRepositoryDrift(ref.watch(appDatabaseProvider)),
);

/// Every card, shared by the screens that show them.
final cardsProvider = StreamProvider<List<OccasionCard>>(
  (ref) => ref.watch(cardRepositoryProvider).watchCards(),
);

final circlesProvider = StreamProvider<List<Circle>>(
  (ref) => ref.watch(circleRepositoryProvider).watchCircles(),
);

final circlesByPersonProvider = StreamProvider<Map<String, List<Circle>>>(
  (ref) => ref.watch(circleRepositoryProvider).watchCirclesByPerson(),
);

final photoRepositoryProvider = Provider<PhotoRepository>(
  (ref) =>
      PhotoRepositoryLocal(PhotoPickerSystem(), getApplicationSupportDirectory),
);

/// Where photos are, to show them; read once, as it never moves.
final photosDirectoryProvider = FutureProvider<String>(
  (ref) => ref.watch(photoRepositoryProvider).directory(),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryDrift(ref.watch(appDatabaseProvider)),
);

final timeZoneServiceProvider = Provider<TimeZoneService>(
  (ref) => const TimeZoneServiceLocal(),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationServiceLocal(
    FlutterLocalNotificationsPlugin(),
    ref.watch(timeZoneServiceProvider),
    ref.watch(clockProvider),
  ),
);

final reminderCopyProvider = Provider<Future<ReminderCopy> Function()>(
  (ref) =>
      () => ReminderCopyL10n.forLocales(
        WidgetsBinding.instance.platformDispatcher.locales,
      ),
);

final deleteCardProvider = Provider<DeleteCard>(
  (ref) => DeleteCard(
    cards: ref.watch(cardRepositoryProvider),
    photos: ref.watch(photoRepositoryProvider),
  ),
);

final rebookRemindersProvider = Provider<RebookReminders>((ref) {
  final rebook = RebookReminders(
    cards: ref.watch(cardRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    notifications: ref.watch(notificationServiceProvider),
    loadCopy: ref.watch(reminderCopyProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(rebook.dispose);
  return rebook;
});

final explainNotificationsProvider = Provider<ExplainNotifications>(
  (ref) => ExplainNotifications(
    settings: ref.watch(settingsRepositoryProvider),
    cards: ref.watch(cardRepositoryProvider),
    notifications: ref.watch(notificationServiceProvider),
    rebook: () => ref.read(rebookRemindersProvider)(),
  ),
);

final systemSettingsServiceProvider = Provider<SystemSettingsService>(
  (ref) => const SystemSettingsServiceLocal(),
);

final turnOnNotificationsProvider = Provider<TurnOnNotifications>(
  (ref) => TurnOnNotifications(
    settings: ref.watch(settingsRepositoryProvider),
    notifications: ref.watch(notificationServiceProvider),
    systemSettings: ref.watch(systemSettingsServiceProvider),
    rebook: () => ref.read(rebookRemindersProvider)(),
  ),
);

final reminderSettingsProvider = StreamProvider(
  (ref) => ref.watch(settingsRepositoryProvider).watchReminderSettings(),
);

final appInfoServiceProvider = Provider<AppInfoService>(
  (ref) => const AppInfoServiceLocal(),
);

final filePickServiceProvider = Provider<FilePickService>(
  (ref) => const FilePickServiceLocal(),
);

final calendarServiceProvider = Provider<CalendarService>(
  (ref) => const CalendarServiceLocal(),
);

final contactsServiceProvider = Provider<ContactsService>(
  (ref) => const ContactsServiceLocal(),
);

/// Contacts access, checked again each time the app comes back, as it may
/// have been turned on in Settings (spec 008 story 2.2).
final contactsAccessProvider = StreamProvider<DeviceAccess>((ref) async* {
  final contacts = ref.watch(contactsServiceProvider);
  yield await contacts.access();
  await for (final _ in ref.watch(appResumesProvider)) {
    yield await contacts.access();
  }
});

final phoneServiceProvider = Provider<PhoneService>(
  (ref) => const PhoneServiceLocal(),
);

final shareServiceProvider = Provider<ShareService>(
  (ref) => const ShareServiceLocal(),
);

final openedFileServiceProvider = Provider<OpenedFileService>(
  (ref) => OpenedFileServiceLocal(),
);

/// Read once: the version can't change while the app runs.
final appVersionProvider = FutureProvider<String>(
  (ref) => ref.watch(appInfoServiceProvider).version(),
);

/// Opens the route of a tapped notification, then rebooks now, on every
/// change and on every resume (FR-011).
final remindersProvider = FutureProvider<void>((ref) async {
  final notifications = ref.watch(notificationServiceProvider);
  final router = ref.watch(routerProvider);
  final rebook = ref.watch(rebookRemindersProvider);
  await notifications.initialize(onTap: router.go);
  if (await notifications.launchRoute() case final route?) router.go(route);
  rebook.start();
  final lifecycle = AppLifecycleListener(onResume: () => unawaited(rebook()));
  ref.onDispose(lifecycle.dispose);
});
