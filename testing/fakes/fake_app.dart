import 'package:datebook/config/dependencies.dart';
import 'package:flutter_riverpod/misc.dart';

import 'fake_app_info_service.dart';
import 'fake_calendar_service.dart';
import 'fake_card_repository.dart';
import 'fake_circle_repository.dart';
import 'fake_contacts_service.dart';
import 'fake_file_pick_service.dart';
import 'fake_library.dart';
import 'fake_notification_service.dart';
import 'fake_opened_file_service.dart';
import 'fake_phone_service.dart';
import 'fake_photo_repository.dart';
import 'fake_reminder_copy.dart';
import 'fake_settings_repository.dart';
import 'fake_share_service.dart';
import 'fake_system_settings_service.dart';
import 'fixed_clock.dart';

/// Overrides every provider that reaches the device, so the whole app runs
/// in a widget test.
List<Override> fakeAppOverrides({
  FakeLibrary? library,
  FakeNotificationService? notifications,
  FixedClock? clock,
  FakePhotoRepository? photos,
  FakeSystemSettingsService? systemSettings,
  FakeFilePickService? files,
  FakeOpenedFileService? openedFiles,
  FakeShareService? share,
  FakeContactsService? contacts,
  FakeCalendarService? calendar,
  FakePhoneService? phone,
}) {
  final store = library ?? FakeLibrary();
  final time = clock ?? FixedClock(DateTime(2026, 12, 14, 12));
  return [
    clockProvider.overrideWithValue(time),
    cardRepositoryProvider.overrideWithValue(FakeCardRepository(store, time)),
    circleRepositoryProvider.overrideWithValue(FakeCircleRepository(store)),
    settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository(store)),
    photoRepositoryProvider.overrideWithValue(photos ?? FakePhotoRepository()),
    notificationServiceProvider.overrideWithValue(
      notifications ?? FakeNotificationService(),
    ),
    reminderCopyProvider.overrideWithValue(() async => FakeReminderCopy()),
    systemSettingsServiceProvider.overrideWithValue(
      systemSettings ?? FakeSystemSettingsService(),
    ),
    appInfoServiceProvider.overrideWithValue(const FakeAppInfoService()),
    filePickServiceProvider.overrideWithValue(files ?? FakeFilePickService()),
    openedFileServiceProvider.overrideWithValue(
      openedFiles ?? FakeOpenedFileService(),
    ),
    shareServiceProvider.overrideWithValue(share ?? FakeShareService()),
    phoneServiceProvider.overrideWithValue(phone ?? FakePhoneService()),
    calendarServiceProvider.overrideWithValue(
      calendar ?? FakeCalendarService(),
    ),
    contactsServiceProvider.overrideWithValue(
      contacts ?? FakeContactsService(),
    ),
  ];
}
