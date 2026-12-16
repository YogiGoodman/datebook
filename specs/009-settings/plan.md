# 009. Settings: plan

**Spec:** [spec.md](spec.md)

## Approach

Settings is one sheet, opened by the Settings button in Coming up's bottom bar (D47), which is enabled by this spec. It rises from the bottom like the editor, with a close button at the top leading edge and the title "Settings" in the middle, and changes apply as they are made, so there is no Save (HIG [Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets), M3 [full-screen dialogs](https://m3.material.io/components/dialogs/guidelines)). Its rows are the editor's grouped rows (`FieldGroup`, `SwitchRow`, `ValueRow`, D89, FR-001), so both platforms read the same.

Three groups, top to bottom:

1. **Monthly digest.** A switch, "Monthly digest", with the line "A week before each month with dates" (story 1.1). While it is on, a Time row shows the digest time in the locale's format (`MaterialLocalizations.formatTimeOfDay` with `alwaysUse24HourFormat`, [date and time guide](../../docs/guides/date-and-time.md)). Tapping it opens the platform time picker: the iOS time wheels in a bottom popup with Done, as the editor's date wheels; Material's time picker on Android. Each change is saved through `SettingsRepository.saveReminderSettings` (FR-002), and `RebookReminders` already rebooks from the settings stream (spec 004 FR-011), so nothing else rebooks.
2. **Backup.** An Export row, with the footer "Your phone's own backup already includes Datebook. Export makes a copy you can keep anywhere." (story 2.1, D69).
3. **About.** A Version row showing the app's version, the footer "Nothing leaves your phone.", and an Open-source licences row that opens Flutter's licence page, which lists every package's licence (story 3.1).

When notifications aren't allowed, the digest group shows "Monthly digest is off", the line "Notifications are off for Datebook.", and a Turn on notifications button instead of the switch and time (story 1.4). Nothing else in the app mentions it (D32). Whether notifications are allowed is read when Settings opens and each time the app comes back to the front, so returning from the system settings page updates it.

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/domain/use_cases/turn_on_notifications.dart` | domain | Ask once, then open the system page; rebook when allowed |
| `lib/data/repositories/settings/settings_repository.dart` | repositories | `SettingsFlag.notificationsAsked` |
| `lib/ui/settings/view_models/settings_view_model.dart` | ui | The reminder settings, whether notifications are allowed, the version; toggling, picking a time, turning notifications on |
| `lib/ui/settings/widgets/settings_screen.dart` | ui | The sheet and its three groups |
| `lib/ui/settings/widgets/time_field.dart` | ui | The platform time picker |
| `lib/ui/core/ui/sheet_transition.dart` | ui | `sheetPage`, moved from `card_editor` now that two features rise as sheets |
| `lib/ui/core/ui/wheel_popup.dart` | ui | iOS's wheels in a bottom popup with Done, taken out of the editor's date field for the time wheels |
| `lib/ui/core/ui/form_rows.dart` | ui | `NavRow`, `ActionRow`, `InfoRow`, `GroupFooter`, and a line under a `SwitchRow`; titles in iOS rows wrap at large text |
| `lib/data/services/system_settings/system_settings_service.dart` | services | Opens the app's notification page in the system settings (`app_settings`) |
| `lib/data/services/app_info/app_info_service.dart` | services | The app's version (`package_info_plus`) |
| `lib/config/dependencies.dart` | config | Providers for the two services |
| `lib/routing/routes.dart`, `router.dart` | routing | `/settings`, as a sheet |
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | ui | The Settings button, now enabled |
| `lib/l10n/app_en.arb` | ui | The screen's strings |
| `testing/fakes/fake_system_settings_service.dart`, `fake_app_info_service.dart` | test | Fakes |
| `test/ui/settings/widgets/settings_screen_test.dart` | test | Stories 1 to 3, FR-001 to FR-003 |
| `test/ui/settings/view_models/settings_view_model_test.dart` | test | Saving, rebooking, turning notifications on |

## Decisions

- **A sheet, not a pushed page.** Coming up has no navigation bar to push from, and Settings is a short, self-contained task that ends where it started, which is what sheets are for (HIG Sheets). It uses the editor's presentation and close button (D96, D97) on both platforms, so Android matches iOS (owner's Android direction). [Raised with the owner in this spec's pull request.]
- **Turn on notifications asks the system first, then opens its settings.** Story 1.4 says the button opens the system settings page. On iOS the app has no notification page in the Settings app until it has asked once, and someone who chose Not now on the editor's explainer (spec 007 story 4) has never been asked. So if Datebook has never asked, the button shows the system prompt; once it has asked, the button opens the app's notification page in the system settings. A new flag, `notifications.asked`, is written whenever the system prompt is requested, by the explainer too, in `TurnOnNotifications` (`lib/domain/use_cases/`). A flag rather than the system's answer, because iOS's "not decided" and "denied" read the same through `flutter_local_notifications`, and opening Settings straight after someone taps Don't Allow would push them. [Raised with the owner in this spec's pull request.]
- **The time row shows only while the digest is on.** A switch can reveal or hide the settings that depend on it ([HIG Toggles](https://developer.apple.com/design/human-interface-guidelines/toggles)), as the Settings app does. The stored time is kept while the digest is off.
- **About is a group inside Settings, not a page of its own.** Three short rows don't need another level, and HIG asks to keep in-app settings few and close at hand ([HIG Settings](https://developer.apple.com/design/human-interface-guidelines/settings)). Story 3.1's content is unchanged. [Raised with the owner in this spec's pull request.]
- **Export is drawn disabled until spec 013**, as Import from Contacts is on the welcome until spec 012, and actions without screens are in spec 006 (FR-004). Spec 013 enables it.
- **Two packages, each in the decision log** (A23, A24): [app_settings](https://pub.dev/packages/app_settings) opens the app's own notification page (`UIApplication.openNotificationSettingsURLString` on iOS 16 and later, `ACTION_APP_NOTIFICATION_SETTINGS` on Android), and [package_info_plus](https://pub.dev/packages/package_info_plus) (Flutter Community) reads the version from the build. Writing either as our own platform channel would add Swift and Kotlin the project doesn't have yet, for no gain.
- **`sheetPage` moves to `lib/ui/core/ui/`**, because one feature must not import another (`test/architecture_test.dart`).

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| Story 1.1 | `test/ui/settings/widgets/settings_screen_test.dart` | `'S1.1 the switch and the time in the locale format'` (12-hour and 24-hour) |
| Story 1.2 | same | `'S1.2 turning the digest off books no digests and keeps nudges'` |
| Story 1.3 | same | `'S1.3 a new time rebooks every reminder at it'` (iOS wheels and Android picker) |
| Story 1.4 | same | `'S1.4 notifications off shows the off state'`, `'S1.4 Turn on asks first, then opens the system page'` |
| Story 1.4 (no nagging) | `test/ui/coming_up/widgets/coming_up_screen_test.dart` | `'009 S1.4 Coming up says nothing when notifications are off'` |
| Story 2.1 | settings screen test | `'S2.1 Export and the backup line'` |
| Story 3.1 | same | `'S3.1 the version, the privacy line and the licences'` |
| FR-001 | same | `'FR-001 one scrolling screen in grouped rows'` (iOS and Android, 200% text) |
| FR-002 | `test/ui/settings/view_models/settings_view_model_test.dart` | `'FR-002 changes go through SettingsRepository'` |
| Story 1.4 (ask once) | `test/domain/use_cases/turn_on_notifications_test.dart` | `'asks the first time, then opens the system page'` |
| FR-003 | settings screen test | `'FR-003 no theme, language, lead days or frequency'` |
| D47 | Coming up test | `'009 the Settings button opens Settings'` |

## Risks

- Opening the system settings page and the real version can't run in a widget test. Both are behind fakes; the device checklist covers them on both phones.
- iOS returns from its Settings app without telling the app what changed. Re-reading on resume covers it.
