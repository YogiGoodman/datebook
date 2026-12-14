# 004. Reminders: plan

**Spec:** [spec.md](spec.md)

## Approach

Three pieces, one per layer:

1. **Planner** (`lib/domain/reminders/`, pure): from cards, now and settings, decide which reminders exist, when they fire, and their structured content.
2. **Copy** (`ReminderCopy` port in the domain, `ReminderCopyL10n` in `lib/ui/core/localization/`): turn structured content into localised title and body ([A18](../../docs/architecture/decisions.md#a18-notification-text-is-written-by-a-localised-copy-port)).
3. **Booking** (`NotificationService` in `lib/data/services/notifications/`): make the OS's pending list equal the plan.

`RebookReminders` (a use case) runs the pipeline. `remindersProvider` in `lib/config/dependencies.dart` initialises notifications, follows the notification that opened the app, starts `RebookReminders` (which subscribes to the card and settings streams) and rebooks on every resume with an `AppLifecycleListener`. `DatebookApp` reads it once in `initState`, so the UI layer never touches the notification service.

## Packages

```sh
flutter pub add flutter_local_notifications timezone flutter_timezone
```

Recorded in [A7](../../docs/architecture/decisions.md#a7-flutter_local_notifications-with-inexact-alarms). Android also needs core library desugaring (`isCoreLibraryDesugaringEnabled = true` and `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")` in `android/app/build.gradle.kts`), as the plugin's README requires.

## Files

| File | What it holds |
|---|---|
| `lib/domain/reminders/reminder.dart` | `ReminderKind`, `ReminderLine`, freezed `PlannedReminder`, freezed `Reminder` |
| `lib/domain/reminders/plan_reminders.dart` | `planReminders`, `digestNotificationId`, `nudgeNotificationId` |
| `lib/domain/reminders/reminder_copy.dart` | `abstract interface class ReminderCopy` |
| `lib/domain/use_cases/rebook_reminders.dart` | `RebookReminders` |
| `lib/data/services/notifications/notification_service.dart` | `abstract interface class NotificationService` |
| `lib/data/services/notifications/notification_service_local.dart` | flutter_local_notifications implementation |
| `lib/data/services/time_zone/time_zone_service.dart` | `abstract interface class TimeZoneService { Future<String> currentZone(); }` and `TimeZoneServiceLocal` |
| `lib/ui/core/localization/reminder_copy_l10n.dart` | `ReminderCopyL10n(AppLocalizations, String dateLocale)` and `ReminderCopyL10n.forLocales(deviceLocales)`, which resolves the message language and keeps the device's region for dates |
| `lib/l10n/app_en.arb` | The messages below |
| `lib/config/dependencies.dart` | `notificationServiceProvider`, `timeZoneServiceProvider`, `reminderCopyProvider` (a loader, so copy uses the locale at booking time), `rebookRemindersProvider`, `remindersProvider` |
| `lib/ui/core/datebook_app.dart` | Reads `remindersProvider` once |
| `android/app/src/main/AndroidManifest.xml` | `RECEIVE_BOOT_COMPLETED`; `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver` as in the plugin README |
| `ios/Runner/AppDelegate.swift` | `UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate` |
| `testing/fakes/fake_notification_service.dart`, `fake_time_zone_service.dart`, `fake_reminder_copy.dart` | In-memory pending list with a gate and a failure switch; settable zone; plain copy |
| `testing/fakes/fake_app.dart` | `fakeAppOverrides()`: every provider that reaches the device, faked, for widget tests of the whole app |
| `test/domain/reminders/plan_reminders_test.dart` | Stories 1, 2 (structure), 4, 5, 6 |
| `test/ui/core/localization/reminder_copy_l10n_test.dart` | Story 2 text |
| `test/domain/use_cases/rebook_reminders_test.dart` | Story 3, coalescing |
| `test/data/services/notifications/notification_service_local_test.dart` | `bookingTime` in the eight zones from the date and time guide and across daylight saving gaps and repeats; `replaceAll` against the plugin's mocked Android channel |
| `test/ui/core/datebook_app_test.dart` | Booking on start, rebooking on resume, notification routes |
| `integration_test/reminders_test.dart` | Books on a device and reads `pendingNotificationRequests` |

## Types and signatures

```dart
enum ReminderKind { digest, dayBefore }

/// One card's entry in a digest or nudge, before it is put into words.
@freezed
abstract class ReminderLine with _$ReminderLine {
  const factory ReminderLine({
    required OccasionKind kind,
    required List<String> names,   // in card order
    required LocalDate on,         // the occurrence, 29 February rule applied
    int? count,                    // from countAt; null for memorial or unknown year
    String? label,                 // for OccasionKind.other
  }) = _ReminderLine;
}

@freezed
abstract class PlannedReminder with _$PlannedReminder {
  const factory PlannedReminder({
    required ReminderKind kind,
    required String key,           // digest-2027-01, nudge-<id>-2027-01-01
    required int notificationId,
    required LocalDateTime fireAt,
    required int year,             // of the digest's month, or of the occurrence
    required int month,
    required List<ReminderLine> lines,
    required bool isLastDigest,
    required String route,         // /coming-up?month=2027-01 or /coming-up?card=<id>
  }) = _PlannedReminder;
}

/// A reminder with its words, ready to book.
@freezed
abstract class Reminder with _$Reminder {
  const factory Reminder({
    required int notificationId,
    required LocalDateTime fireAt,
    required String title,
    required String body,
    required String route,
  }) = _Reminder;
}

List<PlannedReminder> planReminders(List<OccasionCard> cards, LocalDateTime now, ReminderSettings settings);

abstract interface class ReminderCopy {
  String digestTitle(int year, int month);                          // DateFormat.MMMM
  String digestBody(List<ReminderLine> lines, {required bool isLastDigest});
  String nudgeTitle();
  String nudgeBody(ReminderLine line);
  String channelName();                                             // "Monthly digest"
}

abstract interface class NotificationService {
  Future<void> initialize({required void Function(String route) onTap}); // never asks permission
  Future<String?> launchRoute();                    // route of the notification that opened the app
  Future<bool> requestPermission();                 // used by spec 007
  Future<Result<void>> replaceAll(List<Reminder> reminders, {required String channelName});
}

class RebookReminders {
  RebookReminders({required CardRepository cards, required SettingsRepository settings,
      required NotificationService notifications, required Future<ReminderCopy> Function() loadCopy,
      required Clock clock});
  void start();                                     // subscribes to cards and settings
  Future<Result<List<Reminder>>> call();            // coalesces concurrent calls
  Future<void> dispose();
}
```

### Planner algorithm

1. **Bookable months.** From the first of now's month, step one month at a time; keep a month if `fireAt = (first of month − leadDays) at hour:minute` is after now; stop at `horizonMonths` kept.
2. **Digests** (if enabled). For each bookable month, take cards with `occasion.month == month`, make a `ReminderLine` with `on = occurrenceInYear(year, month, day)` and `count = countAt(...)`, sort by `on` then names. Skip empty months. Mark the last one `isLastDigest`.
3. **Nudges.** Horizon end is the last day of the last bookable month. For each card with `remindDayBefore`, walk occurrences from `nextOccurrence(month, day, now.date)` while on or before the horizon end; plan a nudge at `(on − 1 day) at hour:minute` when after now.
4. **Cap.** Keep all digests, then nudges sorted by fire time up to `maxPending − digests`. Sort the result by fire time.

### Booking

`NotificationServiceLocal.replaceAll`:

1. Initialise the timezone database once (`timezone/data/latest_all.dart`).
2. Look up the device's current zone with `TimeZoneService`, every call.
3. Cancel each pending id not in the plan.
4. `zonedSchedule(id, bookingTime(fireAt, zone), details, androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, title, body, payload: route)` for each reminder still in the future. `bookingTime` builds a `TZDateTime` and corrects the two daylight saving cases in the date and time guide, because `TZDateTime` alone moves a skipped time forward by the gap and picks the second of a repeated time.

Notification details: Android channel `monthly_digest`, name "Monthly digest" (from ARB), default importance, small icon `@drawable/ic_notification` (a white silhouette added in spec 015; `@mipmap/ic_launcher` until then); iOS `threadIdentifier: 'digest'`.

### ARB messages

```json
"digestLineBirthdayCount": "{names} turns {count} on {date}",
"digestLineBirthday": "{names}'s birthday on {date}",
"digestLineAnniversaryCount": "{names} {count, plural, =1{1 year} other{{count} years}} on {date}",
"digestLineAnniversary": "{names}'s anniversary on {date}",
"digestLineMemorial": "Remembering {names} on {date}",
"digestLineOther": "{names}: {label} on {date}",
"digestJoinOne": "{a}.",
"digestJoinTwo": "{a} and {b}.",
"digestJoinThree": "{a}, {b} and {c}.",
"digestJoinMore": "{a}, {b}, and {count} more.",
"digestKeepGoing": "Open Datebook to keep your reminders going.",
"nudgeTitle": "Tomorrow",
"nudgeBirthdayCount": "{names} turns {count} tomorrow.",
"nudgeBirthday": "{names}'s birthday is tomorrow.",
"nudgeAnniversaryCount": "{names}: {count, plural, =1{1 year} other{{count} years}} tomorrow.",
"nudgeAnniversary": "{names}'s anniversary is tomorrow.",
"nudgeMemorial": "Remembering {names} tomorrow.",
"nudgeOther": "{names}: {label} tomorrow.",
"namesTwo": "{a} & {b}",
"namesMany": "{rest} & {last}",
"notificationChannelName": "Monthly digest"
```

Each with a `@` entry describing it and typing `count` as `int` and the rest as `String`. `date` is pre-formatted with `DateFormat.MMMMd(localeName)`.

## Test plan

| Requirement or scenario | Test file |
|---|---|
| Story 1, 1 to 4; FR-002 | `plan_reminders_test.dart` |
| Story 2, 1 to 6; FR-004, FR-005 | `reminder_copy_l10n_test.dart` with `lookupAppLocalizations(const Locale('en', 'GB'))` |
| Story 3, 1 to 4; FR-011 | `rebook_reminders_test.dart` with fakes and `FixedClock` |
| Story 4; FR-006 | `plan_reminders_test.dart`: `'never plans more than 64, keeping every digest'` |
| Story 5, 1 to 3; FR-007 | `plan_reminders_test.dart` |
| Story 6 | `plan_reminders_test.dart` |
| Story 7; FR-013 | `plan_reminders_test.dart` (routes) |
| FR-003 | `plan_reminders_test.dart`: ids are stable and unique |
| FR-008, edge daylight saving | `notification_service_local_test.dart` across the eight zones |
| SC-002 | Manual device checklist in the [date and time guide](../../docs/guides/date-and-time.md#testing-dates), recorded in the pull request |

## Risks

- **iOS keeps undelivered notifications from an earlier booking with the same id.** Rebooking with the same id replaces it; covered by the idempotency scenario on device.
- **Plugin API changes.** Wrapped by `NotificationService`; only `notification_service_local.dart` changes.
