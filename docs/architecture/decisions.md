# Architecture decisions

Each entry records one decision: what was chosen, why, and what it costs. The format is a compact [architecture decision record](https://adr.github.io/). Entries are never edited after they are accepted, except to mark them superseded; a change of mind is a new entry that names the one it replaces. Product and design decisions live in the [UX decision log](../reference/ux-decision-log.md#decision-log) (D01 to D79), so this file covers code and tooling only.

| ID | Decision | Status |
|---|---|---|
| A1 | Flutter, one codebase for iOS and Android | Accepted |
| A2 | Layers from the Flutter architecture guide, with a pure Dart domain | Accepted |
| A3 | Riverpod for state and dependency injection, without code generation | Accepted |
| A4 | drift for the local database | Accepted |
| A5 | freezed for immutable models | Accepted |
| A6 | go_router for navigation and notification deep links | Accepted |
| A7 | flutter_local_notifications with inexact alarms | Accepted |
| A8 | Errors as values with `Result<T>` | Accepted |
| A9 | First released file format is `formatVersion` 1 | Accepted |
| A10 | Generated code is git-ignored | Accepted |
| A11 | The Flutter version is pinned in `pubspec.yaml` | Accepted |
| A12 | US spelling in code, British in prose and copy | Accepted |
| A13 | Lightweight spec-driven development | Accepted |
| A14 | Flutter's own localisation tooling (ARB and gen-l10n) | Accepted |
| A15 | Fakes, not a mocking library | Accepted |
| A16 | App identifiers | Accepted |
| A17 | path_provider and uuid for storage location and ids | Accepted |
| A18 | Notification text is written by a localised copy port | Accepted |
| A19 | Squash and merge, one commit per pull request | Accepted |
| A20 | cupertino_ui as a direct dependency | Accepted |

---

### A1. Flutter, one codebase for iOS and Android

- **Context.** Datebook targets iPhone, iPad, Mac and Android, built by one person.
- **Decision.** Flutter and Dart. The Mac runs the iPad app, so there is no macOS target. Platforms are `ios` and `android` only.
- **Consequences.** Native code only where Flutter can't reach: home screen widgets (WidgetKit, Glance) and iOS haptic preparation.
- **Source.** [v1 plan](../reference/v1-architecture-plan.md#summary).

### A2. Layers from the Flutter architecture guide, with a pure Dart domain

- **Context.** The v1 plan grouped code by feature under `lib/features/` with a pure domain. The Flutter team's own [architecture guide](https://docs.flutter.dev/app-architecture/guide) and [recommendations](https://docs.flutter.dev/app-architecture/recommendations) describe views, view models, repositories, services and optional use cases, shown in the [Compass app](https://github.com/flutter/samples/tree/main/compass_app).
- **Decision.** Use the guide's layers and Compass's folders (`ui/`, `domain/`, `data/`, `routing/`, `config/`, `utils/`, top-level `testing/`). Keep the plan's pure Dart core inside `domain/` for the date engine, reminder planner and file contract. Add use cases only where the guide says to.
- **Consequences.** Anyone who knows the official guide can find their way around. The domain core stays testable in milliseconds. This amends the plan's `features/` layout.

### A3. Riverpod for state and dependency injection, without code generation

- **Context.** The plan chose Riverpod. Compass uses `provider` and `ChangeNotifier`.
- **Decision.** [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) 3.x, with hand-written providers. View models are `Notifier`, `AsyncNotifier` or `StreamNotifier` classes. No `riverpod_generator`.
- **Consequences.** One fewer code generator (C1). Streams from drift map straight to `AsyncValue`, which gives loading and error states for free. Tests override providers in a `ProviderContainer`.

### A4. drift for the local database

- **Context.** The data is relational (people, occasions, joins, circles) and must migrate safely for years.
- **Decision.** [drift](https://pub.dev/packages/drift) on SQLite, opened with `drift_flutter`. Step-by-step migrations with committed schema snapshots, as [Immich mobile](https://github.com/immich-app/immich/tree/main/mobile/drift_schemas) does.
- **Consequences.** Typed queries, reactive streams and migration tests out of the box. Adds `build_runner`.

### A5. freezed for immutable models

- **Decision.** [freezed](https://pub.dev/packages/freezed) for domain models and UI state: value equality, `copyWith` and sealed unions without hand-written boilerplate.
- **Consequences.** Shares `build_runner` with drift. Models never use JSON code generation: the file contract has a hand-written codec, because it must keep unknown fields and read old versions (C3).

### A6. go_router for navigation and notification deep links

- **Decision.** [go_router](https://pub.dev/packages/go_router), published by the Flutter team. Every screen has a path, and a notification payload is a path.
- **Consequences.** Opening from a digest, a widget or a shared file goes through one mechanism. Predictive back on Android works with it.

### A7. flutter_local_notifications with inexact alarms

- **Context.** iOS keeps at most 64 pending local notifications per app. Since Android 14, [`SCHEDULE_EXACT_ALARM` is denied by default](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms) and `USE_EXACT_ALARM` is for alarm-clock and calendar apps.
- **Decision.** [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) with `timezone` and `flutter_timezone`. Android uses `AndroidScheduleMode.inexactAllowWhileIdle`. The app requests neither exact-alarm permission. The plugin's boot receiver restores reminders after a reboot.
- **Consequences.** A digest may arrive some minutes late, which doesn't matter for a note a week ahead. The app must rebook on time-zone changes itself (see the [date and time guide](../guides/date-and-time.md#time-zone-changes-and-travel)). Version 23 and its androidx.core dependency need `compileSdk` 37, so `android/app/build.gradle.kts` sets it explicitly instead of Flutter's default (36 in Flutter 3.50); `targetSdk` and `minSdk` stay on Flutter's defaults.

### A8. Errors as values with `Result<T>`

- **Decision.** A sealed `Result<T>` (`Ok` or `Err`) in `lib/utils/result.dart`, as in [Compass](https://github.com/flutter/samples/blob/main/compass_app/app/lib/utils/result.dart). `Err` instead of Compass's `Error`, so it never shadows `dart:core`'s `Error`.
- **Consequences.** Every failure the person can act on is visible in the type. Programming errors still throw.

### A9. First released file format is `formatVersion` 1

- **Context.** The v1 plan sketched a nested format as version 1, and the pre-build review added the occasion-to-people join as version 2. Neither has shipped.
- **Decision.** The first released format is the flat shape in the [data model](data-model.md#the-datebook-file), numbered `formatVersion` 1. The file key is `formatVersion` (not `schemaVersion`), so it can't be confused with the database schema.
- **Consequences.** No reader for a format nobody has (C1).

### A10. Generated code is git-ignored

- **Decision.** `*.g.dart`, `*.freezed.dart` and generated localisations are not committed. Setup and continuous integration regenerate them. This matches [Immich mobile](https://github.com/immich-app/immich/blob/main/mobile/AGENTS.md).
- **Consequences.** Diffs show only what people wrote. A fresh clone needs one codegen command before it builds, documented in [setup](../setup.md).

### A11. The Flutter version is pinned in `pubspec.yaml`

- **Decision.** `environment.flutter` in `pubspec.yaml` holds the exact version. Continuous integration reads it from there. [FVM](https://fvm.app) is optional for local use; if used, `.fvmrc` must match.
- **Consequences.** One place to bump, unlike repos that pin in four places.

### A12. US spelling in code, British in prose and copy

- **Decision.** Identifiers and JSON keys use US spelling (`color`), matching Flutter's `Color` and `ColorScheme`. Documentation and user-facing English use British spelling (colour).
- **Consequences.** No `Colour` type next to `Color`.

### A13. Lightweight spec-driven development

- **Context.** [GitHub Spec Kit](https://github.com/github/spec-kit) defines a constitution, then per feature a spec, a plan and tasks, driven by a CLI and agent commands.
- **Decision.** Keep Spec Kit's documents and their conventions (user stories with priorities, Given/When/Then scenarios, FR and SC numbers, `[NEEDS CLARIFICATION]` markers, numbered tasks). Drop its CLI, scripts and per-agent command files. See [specs/README.md](../../specs/README.md).
- **Consequences.** Any person or agent can follow the process with a text editor.

### A14. Flutter's own localisation tooling

- **Decision.** ARB files in `lib/l10n/` and `flutter gen-l10n`, as in the [Flutter internationalisation guide](https://docs.flutter.dev/ui/internationalization). `intl` for date, number and list formatting. English only in v1.
- **Consequences.** Adding a language is adding one ARB file.

### A15. Fakes, not a mocking library

- **Decision.** Tests use hand-written fakes in `testing/fakes/`, as [Compass](https://github.com/flutter/samples/tree/main/compass_app/app/testing) does. No `mockito` or `mocktail`.
- **Consequences.** Fakes behave like the real thing (an in-memory repository really stores), so tests check behaviour, not call order.

### A16. App identifiers

- **Decision.** Dart package `datebook`. iOS bundle ID and Android application ID `com.smallhourscraft.datebook`, after the owner's developer name, Small Hours Craft. These can't change once the app is published. The Android namespace and Kotlin package, and the `com.yogigoodman.datebook.file` document type, keep the first name: users never see them and changing them gains nothing.
- **History.** The owner chose `com.yogigoodman.datebook` on 14 December 2026. On 18 December 2026 Apple refused to register it to the new developer account, because the owner's personal Apple ID had already claimed it for on-device testing, and a personal team's App ID can't be released. Both IDs moved together so they match.

### A17. path_provider and uuid for storage location and ids

- **Decision.** [path_provider](https://pub.dev/packages/path_provider) (Flutter team) to find Application Support and the Android files directory. [uuid](https://pub.dev/packages/uuid) for version 4 ids created on the device.
- **Consequences.** Ids are stable across export and re-import, which is what lets an import update instead of duplicate.

### A18. Notification text is written by a localised copy port

- **Context.** Notification text is fixed when booked, so it is written by Dart code, not by a widget. The reminder planner is pure Dart, but localised strings come from Flutter's generated `AppLocalizations`.
- **Decision.** The planner returns structured reminders (who, what kind, which date, what count). A `ReminderCopy` interface in `lib/domain/reminders/` turns them into a title and body. Its implementation in `lib/ui/core/localization/` uses `AppLocalizations` and `intl` for the device locale at booking time.
- **Consequences.** The planner stays pure and testable without Flutter; notification copy is translated with everything else (C9).

### A19. Squash and merge, one commit per pull request

- **Context.** Constitution 1.0 asked for one logical change per commit and rebase merging, which keeps every branch commit on `main`. The owner prefers `main` to hold one clean commit per pull request.
- **Decision.** Squash and merge is the only merge method, with linear history required on `main`. The pull request title (`area: summary`) and its "What and why" section become the commit message. C13 is amended to match (constitution 1.1).
- **Consequences.** `main` reads as a list of whole changes, each one buildable and bisectable. Branch commits are working history and are not kept, so a pull request must be one logical change; larger specs are built in several pull requests.


### A20. cupertino_ui as a direct dependency

- **Context.** Material and Cupertino widgets moved out of the Flutter SDK into `material_ui` and `cupertino_ui`. `material_ui` already depends on `cupertino_ui`, but importing a package that isn't a direct dependency is a lint error. The segmented control on iOS is `CupertinoSlidingSegmentedControl` ([v1 plan](../reference/v1-architecture-plan.md#stacks-navigation-and-hints)).
- **Decision.** Add [cupertino_ui](https://pub.dev/packages/cupertino_ui) (Flutter team) as a direct dependency, at the version `material_ui` already resolves.
- **Consequences.** No new code enters the app; iOS-native controls (segmented control, later the hold menu) are available to `lib/ui/core/ui/`.

### A21. image_picker for people's photos

- **Context.** A person's sphere can show a photo (D05, spec 007 story 5). Picking one should use the system photo picker, which needs no library access, and the stored file should be no bigger than the sphere needs.
- **Decision.** [image_picker](https://pub.dev/packages/image_picker) (Flutter team). It opens PHPicker on iOS and the Android photo picker, and resizes with `maxWidth`/`maxHeight`, so no image package is needed. It is wrapped by `PhotoPicker` in `lib/data/services/photos/` and used through `PhotoRepository`, which copies the picked file into the `photos` folder beside the database as `<uuid>.jpg` (data model). `requestFullMetadata: false` means iOS never asks for photo library permission; `NSPhotoLibraryUsageDescription` is still in `Info.plist` because App Store review requires it.
- **Consequences.** Photos stay on the device and travel in backups and `.datebook` files with the rest of the data. Tests use a fake repository and a fake picker; picking a real photo is part of the device check.


### A22. cupertino_icons for iOS icons

- **Context.** On iOS the editor's rows use Cupertino icons: the pop-up arrows (⌃⌄), the menu's checkmark and the row chevron (D89). `CupertinoIcons` only names glyphs; the font comes from a separate package, and without it each glyph drew as a "?" box at the device check on 15 December 2026.
- **Decision.** Add [cupertino_icons](https://pub.dev/packages/cupertino_icons) (Flutter team), the font `CupertinoIcons` draws from. Android keeps Material Icons, which `uses-material-design` already bundles.
- **Consequences.** iOS icons render. A test checks that both icon fonts are in the app's font manifest.

### A23. app_settings to open the system's notification page

- **Context.** When notifications are off, Settings' Turn on notifications opens Datebook's own notification page in the system settings, once Datebook has asked (spec 009 story 1.4). Flutter has no API for it, and the project has no Swift or Kotlin of its own.
- **Decision.** [app_settings](https://pub.dev/packages/app_settings), with `AppSettingsType.notification`: `UIApplication.openNotificationSettingsURLString` on iOS 16 and later, `Settings.ACTION_APP_NOTIFICATION_SETTINGS` on Android 8 and later. It is wrapped by `SystemSettingsService` in `lib/data/services/system_settings/` and used only by the `TurnOnNotifications` use case.
- **Consequences.** No native code in the repository. Tests use a fake; opening the page is part of the device check.

### A24. package_info_plus for the app's version

- **Context.** Settings' About shows the version (spec 009 story 3.1). Dart can't read it from the build without a plugin or a value passed at build time, which could drift from the store version.
- **Decision.** [package_info_plus](https://pub.dev/packages/package_info_plus) (Flutter Community), which reads `CFBundleShortVersionString` and `versionName`, set from `pubspec.yaml`'s `version`. It is wrapped by `AppInfoService` in `lib/data/services/app_info/` and read once through `appVersionProvider`.
- **Consequences.** The version on screen is always the built one. Tests use a fake.


### A25. unorm_dart to fold accents for search

- **Context.** Search matches names ignoring case and accents (spec 011 FR-002), so "zoe" finds "Zoë". That needs Unicode decomposition (NFD), which Dart's core libraries don't have, and a hand-written table of accented letters would miss most of them.
- **Decision.** [unorm_dart](https://pub.dev/packages/unorm_dart) (MIT, pure Dart, Unicode 18), used only by `fold` in `lib/domain/search/`. `fold` decomposes, drops the combining diacritics, recomposes and lower-cases. Vowel signs in scripts such as Devanagari are kept, because they are letters to their readers.
- **Consequences.** No platform code and no network. The domain core may import it (`test/architecture_test.dart`), as it does `uuid`.

### A26. characters to count names as people read them

- **Context.** A name holds up to 100 characters counted as people read them, grapheme clusters (D85). The editor's field counts them that way already. Import (spec 012) has to apply the same limit in the domain core, which can't use Flutter.
- **Decision.** [characters](https://pub.dev/packages/characters) (Dart team) as a direct dependency. Flutter itself depends on it, so nothing new is downloaded. The domain core may import it.
- **Consequences.** The import readers and the editor agree on what 100 characters means.

### A27. archive to read and write `.datebook` files

- **Context.** A `.datebook` file is a zip of `datebook.json` and a `photos/` folder ([data model](data-model.md#the-datebook-file)). Dart's core libraries can't read or write zips.
- **Decision.** [archive](https://pub.dev/packages/archive) (MIT, pure Dart). Only `lib/domain/contract/` uses it.
- **Consequences.** The readers and writers stay pure functions from bytes to values and back (spec 012 FR-001, spec 013 FR-001), tested without a device.

### A28. file_picker for importing a file

- **Context.** Import from a file (spec 012 story 2.1) needs the system document picker: the Files app's picker on iOS and the Storage Access Framework on Android. Flutter has no API for it.
- **Decision.** [file_picker](https://pub.dev/packages/file_picker) (MIT), wrapped by `FilePickService` in `lib/data/services/files/`. It picks any file, because iOS filters only by types an app declares; the import readers refuse what they can't read.
- **Consequences.** No storage permission is needed; the system grants access to the one file picked. Tests use a fake.

### A29. A small bridge, not a package, for files opened from other apps

- **Context.** A `.datebook`, `.vcf`, `.ics` or `.csv` file opened from Files, Mail or the share sheet must open in Datebook (spec 012 story 2.1, FR-004). The plan named [receive_sharing_intent](https://pub.dev/packages/receive_sharing_intent), but on iOS it reads only what its own Share Extension saved to an App Group. A file opened as a document type still needs app code, and the package brings a Share Extension target, an App Group and Photos code with it.
- **Decision.** No package. The document types and the exported `com.yogigoodman.datebook.file` type in `Info.plist`, and intent filters in `AndroidManifest.xml`, let other apps hand Datebook a file. A short class each in `SceneDelegate.swift` and `MainActivity.kt` reads it and pass its name and bytes over the `datebook/opened_files` channel to `OpenedFileService` in `lib/data/services/files/`. Each side keeps files that arrive before Dart listens. The owner chose this over the package on 16 December 2026.
- **Consequences.** No extension, App Group or permission. iOS copies an opened file into `Documents/Inbox`; the bridge deletes it once read. On Android a `.datebook` has no registered type, so Datebook offers to open any zip or octet-stream file and the readers refuse the rest; sharing (`ACTION_SEND`) is offered only for the readable types. Tests use a fake; the channel has its own test.

### A30. share_plus for handing an export to the share sheet

- **Context.** Export (spec 013) ends in the system share sheet, so the person chooses where the file goes: Files, Mail, AirDrop, Drive. Flutter has no API for `UIActivityViewController` or Android's share intent.
- **Decision.** [share_plus](https://pub.dev/packages/share_plus) (BSD-3, Flutter Community), 13.3, wrapped by `ShareService` in `lib/data/services/share/`. The file is written to the temporary folder with `path_provider`, then shared; on iPad the sheet points at the Export button.
- **Consequences.** No permission is needed and nothing leaves the device unless the person picks a destination (C2). Tests use a fake.

### A31. flutter_contacts for importing from Contacts

- **Context.** Import from Contacts (spec 012 story 1, spec 008 story 2) reads each contact's name, birthday, anniversary and spouse or partner, in bulk. Flutter has no API for `CNContactStore` or Android's contacts provider, and the system contact picker returns one contact at a time.
- **Decision.** [flutter_contacts](https://pub.dev/packages/flutter_contacts) (MIT), 2.6, wrapped by `ContactsService` in `lib/data/services/contacts/`. It reads only the name, events and relations, and asks for read access only. A pure `readContacts` in `lib/domain/contract/` turns the contacts into preview cards.
- **Consequences.** The prompt shows only when Import from Contacts is tapped, with the purpose string `NSContactsUsageDescription` on iOS (D32); Android declares `READ_CONTACTS` and not `WRITE_CONTACTS`. iOS's limited access imports the contacts the person chose. Photos and phone numbers aren't read here; the phone number comes with Call and Message (story 4). Tests use a fake.

### A32. device_calendar_plus for importing from Calendar

- **Context.** Import from Calendar (spec 012 story 3) lists the device's calendars and reads a year of their events. Flutter has no API for EventKit or Android's Calendar Provider. The plan named this package; the older device_calendar is unmaintained.
- **Decision.** [device_calendar_plus](https://pub.dev/packages/device_calendar_plus) (MIT), 0.12, wrapped by `CalendarService` in `lib/data/services/calendar/`. It asks for read access, lists calendars and lists events in a range; only all-day events with a yearly rule of interval 1 are passed on. A pure `readCalendarEvents` in `lib/domain/contract/` makes the preview with the same title rule as `.ics` files.
- **Consequences.** The prompt shows only when Import from Calendar is tapped, with `NSCalendarsFullAccessUsageDescription` (iOS 17 and later) and `NSCalendarsUsageDescription` (earlier) on iOS, and `READ_CALENDAR` on Android, without write access. Events come as occurrences, so a card has no year. The package is young (0.x) but maintained and in production use; it sits behind the service, so it can be replaced without touching the rest. Tests use a fake.

### A33. url_launcher for Call and Message

- **Context.** Call and Message on the day (spec 012 story 4) open the system Phone and Messages apps with a number. Flutter has no API for opening `tel:` and `sms:` links.
- **Decision.** [url_launcher](https://pub.dev/packages/url_launcher) (BSD-3, Flutter team), 6.3, wrapped by `PhoneService` in `lib/data/services/phone/`. The number is read from Contacts when today's cards are built, through `ContactsService.phoneOf`, and is never stored (FR-005, the owner's choice on 17 December 2026).
- **Consequences.** No permission is needed. The person confirms the call or message in the system app. Android declares the `tel` and `sms` intents in `<queries>`. Tests use a fake.

### A34. The day-before nudge is offered once and on by default (C11, constitution 1.2)

- **Context.** C11 kept the day-before nudge off by default, so the only reminder most people got was the monthly digest a week before each month. A birthday on the 28th was flagged about five weeks ahead and never again. The v1 review on 17 December 2026 named this the biggest risk to the app being recommended, and the owner chose to make "never miss a birthday" true by default.
- **Decision.** C11 now has the nudge offered once, in the sheet that explains notifications after the first card, as a switch that starts on. Keeping it on turns the nudge on for every card and for new cards; each card keeps its own switch. The digest stays at most one a month.
- **Consequences.** Someone who keeps the default gets one note the day before each date, at the digest time, as well as the monthly digest. People who want only the digest turn it off in one tap, at the moment they decide about notifications. Specs 004 and 007 change in the pull request that builds it.
- **Source.** The owner, 17 December 2026; [HIG Notifications](https://developer.apple.com/design/human-interface-guidelines/notifications) (people should be able to choose which notifications they get, and choose it in context).

### A35. An anniversary's photo stays in formatVersion 1

- **Context.** Spec 018 gives an anniversary its own photo, stored on the occasion. The `.datebook` file needs to carry it.
- **Decision.** An occasion gains an optional `photo`, in the same `photos/<id>.<ext>` form as a person's, and `formatVersion` stays 1. Readers pass over unknown fields by contract, and v1 hadn't shipped when it was added.
- **Consequences.** An older reader imports the file and drops only the couple's photo; a bump would have made it refuse the whole file. Any later reader must treat a missing occasion `photo` as none.
- **Source.** Spec 018, the data model's rules for the `.datebook` file (C3); the owner chose v1 for spec 018 on 17 December 2026.

### A36. Fluent Emoji 3D animals are bundled under the MIT licence

- **Context.** Spec 020 offers ready-made animal faces beside Choose a photo. The app makes no network calls (C2), so the images have to ship inside it, and they have to be ones Datebook may redistribute.
- **Decision.** Bundle 21 faces built from Microsoft's [Fluent Emoji](https://github.com/microsoft/fluentui-emoji) 3D PNGs (MIT licence), as JPEGs at the sphere's size at 3x in `assets/avatars/`. The unmodified sources, the upstream commit and `tool/avatars/generate.sh` live in `tool/avatars/`, so the assets can be rebuilt. The MIT notice ships as `assets/avatars/LICENSE.txt` and is added to Flutter's licence registry at start-up, so it shows in Open-source licences under Fluent Emoji. No package is added.
- **Consequences.** About 280 KB of assets. Microsoft's name appears only in that notice: the MIT licence grants no trademark rights, so the app, its strings, the store listing and screenshots never name Microsoft or Fluent or suggest endorsement. A chosen face is stored as an ordinary photo, so cards never depend on the bundled set staying the same.
- **Source.** Spec 020 FR-001, FR-008 to FR-010; the owner's request of 19 December 2026.
