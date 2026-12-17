# 012. Import: plan

**Spec:** [spec.md](spec.md)

## Approach

Every source becomes the same thing: a **preview** of cards that the person ticks or leaves out, then saves in one go (journey 1). A source only has to turn its input into preview cards. Everything after that is shared: the duplicate check, the preview screen, the save, the rebook of reminders and the move to the soonest card.

**Readers** (FR-001) are pure functions in `lib/domain/contract/`, from bytes or plain values to an `ImportPreview`:

- `.datebook`: the zip's `datebook.json`, read by version as the [data model](../../docs/architecture/data-model.md#the-datebook-file) says. It accepts fields it doesn't know and passes over them, since the database has nowhere to keep them, rather than refusing the file. A newer major `formatVersion` is refused with the app version it needs (story 2.4, C3). Ids are kept, so a re-import updates cards rather than duplicating them (story 2.2). Circles and photos come with it (story 2.3). It is the only reader that makes circles (D49).
- **vCard** (`.vcf`): one card per `BDAY` and per `ANNIVERSARY`, named by `FN`, with the people the vCard has. It reads versions 2.1, 3.0 and 4.0, folded lines and quoted-printable names (Outlook). Dates come as `19661210`, `1966-12-10`, `--1210` or `--12-10`; a year after this one reads as no year. Without `FN`, the name is `N`'s given and family names. `X-ANNIVERSARY` and `X-MS-ANNIVERSARY` count as anniversaries too. Apple's year 1604 with `X-APPLE-OMIT-YEAR` means no year (story 1.4). Apple's `item1.X-ABDATE` with the label `_$!<Anniversary>!$_` is an anniversary.
- **iCalendar** (`.ics`): one card per yearly all-day event (`DTSTART;VALUE=DATE` with `RRULE:FREQ=YEARLY` and no other interval), made from its `SUMMARY` as Calendar's events are (below). The event's first year is kept as the year only when it is before this year. An event on 29 February, or with `BYMONTH=2;BYMONTHDAY=-1`, becomes a 29 February date (story 2.5). Events that aren't yearly or all-day are left out and counted.
- **CSV**: the columns spec 013 writes (`name, kind, date, label, circles`), found by their header in any order and any case. It reads commas or semicolons (Excel in many European locales writes semicolons), a byte-order mark, and quoted fields. Dates are `YYYY-MM-DD` and `--MM-DD`. `kind` is birthday, anniversary, memorial (or "in memory") or other; an empty kind is a birthday, or other when there is a label, and other needs a label. Because Excel and Numbers rewrite dates in the region's own order when a file is saved again (`10/12/1966`), numeric dates are also read in the device's day and month order. A file with no recognisable name and date columns says so. The `circles` column is ignored (D49). "Sam & Leah" on an anniversary row is the couple, as spec 013 writes it.
- **Contacts** and **Calendar** come through services as plain values (names, dates, ids), and pure mappers make the same preview cards.

Anything a reader can't use (a date that doesn't exist, a name longer than 100 characters, an empty name) is left out and counted, and the preview says "3 couldn't be read". A reader never throws on a bad file. A file that isn't the format it claims says "This file couldn't be read".

**Duplicates** (story 1.2). A preview card is a likely duplicate when an existing card has the same kind, the same month and day, and the same name folded as search folds it (spec 011's `fold`). It starts unticked with the line "Already in Datebook". A `.datebook` card whose id already exists is an update, not a duplicate, and starts ticked with "Updates a card".

**The preview** is a full-height sheet like the editor's, with ✕ and a title naming the source ("From Contacts", "From a file"):

- a grid of mini cards in two columns, each row as tall as its fuller card, each with the card's colour, its face, the names, what it is and the date, and a tick in the corner, as the New circle sheet's tiles have (D100). Ticking plays the selection haptic;
- "Select all" or "Select none" in the bar;
- a bottom bar with "24 of 26 selected" and the prominent button "Add 24 cards" (journey 1), dimmed at none;
- "3 couldn't be read" under the grid, when there are any.

An empty source says so in one line, such as "No birthdays or anniversaries in Contacts", with Done, which closes the sheet. A file Datebook can't read, or one from a newer Datebook, says so the same way.

**Saving** (story 1.3) is one `importCards` transaction in `CardRepository`: new people and occasions get new ids, `.datebook` ones keep theirs and overwrite, and circles and photos come with them. Reminders rebook by themselves, because `RebookReminders` already follows the cards stream. The sheet closes, Coming up moves to the soonest imported card with the spring, and the save haptic plays. The notifications explanation follows once, as after a first card (spec 007).

**Where import starts:**

- **The welcome card's Import from Contacts** (spec 008 story 2, drawn disabled until now) is enabled. Since 17 December 2026 it reads Import and opens the same choice of sources as Settings, and the card no longer changes when Contacts is declined (spec 008).
- **Settings** gets **Import** above Export, in the same group. It opens a choice of From a file, From Calendar and From Contacts, in that order (the owner's choice on 17 December 2026): an action sheet on iOS and a modal bottom sheet on Android (D86, D90). Each source joins the choice in its own pull request, because an action sheet has no dimmed action.
- **From a file** opens the system document picker for `.datebook`, `.vcf`, `.ics` and `.csv`.
- **Opening a file from outside** (story 2.1, FR-004): Datebook registers the `.datebook` type and accepts `.vcf`, `.ics` and `.csv`. On iOS these are document types and the exported `com.yogigoodman.datebook.file` type, so a file opens in Datebook from Files, Mail or the share sheet. On Android they are intent filters for `ACTION_VIEW` (with zip and octet-stream too, since `.datebook` has no registered type) and `ACTION_SEND` (only the readable types). A small bridge in `SceneDelegate.swift` and `MainActivity.kt` hands the file to `OpenedFileService`, in place of receive_sharing_intent (A29) The owner chose the bridge over the package on 16 December 2026 (A29). The file's preview opens over the screen that's showing, which is Coming up on a cold start, so an open editor keeps its draft.

**Contacts** (story 1). The system prompt shows only when Import from Contacts is tapped, with spec 008's purpose string (D32). With access, the service reads each contact's name, birthday, anniversary and partner. Each birthday is a card. An anniversary becomes one shared card when the contact names a spouse or partner who is also being imported with the same anniversary date. Otherwise it is one card per contact (story 1.5; the owner's choice on 17 December 2026). Either contact naming the other as spouse, partner, husband, wife or domestic partner counts, compared as search folds names. `flutter_contacts` reads the contacts behind `ContactsService` (A31), and the pure `readContacts` makes the preview. Photos aren't imported (C1; the v1 plan lists only dates for Contacts). Once Contacts is declined the system won't ask again, so Import from Contacts then shows an alert, "Contacts is off for Datebook", with Open Settings; declining at the prompt itself shows nothing more, since the person has just answered. iOS's limited access works the same way, with the contacts the person chose.

**Calendar** (story 3). After the prompt, the person picks calendars from a list of the device's calendars, all unticked except any named "Birthdays", which isn't offered because Contacts already covers it. The service lists the next year's events from the chosen calendars. Each yearly all-day event becomes one card, once per event even when it occurs twice in the window. A title of the form "Mum's birthday" or "Sam & Leah's anniversary" becomes that person's birthday or the couple's anniversary; any other title becomes an "other" card named and labelled by it (the owner's choice on 16 December 2026, amending story 3.1). "In memory of Grandad" becomes his "In memory" day, as spec 013 writes it. The same rule reads `.ics` files. The calendars are a list of switches in a sheet, all off, with "N calendars chosen" and Show dates, which opens the preview in the sheet's place ([HIG Toggles](https://developer.apple.com/design/human-interface-guidelines/toggles), [M3 switches](https://m3.material.io/components/switch/guidelines)). Calendar gives occurrences rather than a series' first date, so its cards have no year. `device_calendar_plus` reads Calendar behind `CalendarService` (A32); a declined Calendar works as a declined Contacts does.

**Call and Message on the day** (story 4, FR-005). A person imported from Contacts keeps that contact's identifier in a new `people.contact_id` column (schema version 2, with its migration and test, C3). The phone number is read from Contacts when the card shows on the day, and never stored (the owner's choice on 17 December 2026). The service picks the mobile number, else the first. With no number, no access, or an "In memory" card, no buttons show (stories 4.3 and 4.4). Call opens `tel:` and Message opens `sms:` in the system apps (story 4.2). On a shared card with two numbers, Call and Message ask which person, in an action sheet on iOS and a simple dialog on Android, as Add to circle asks (D100). The buttons sit in the footer under what the day is, in the card's ink on its tile colour. A screen reader gets "Call Sam" and "Message Sam" as the card's actions, because the drawn card is hidden from it (spec 005 FR-003). Coming up reads the numbers for today's cards when it builds, without asking for Contacts (A33). `contact_id` stays out of `.datebook` files, because a contact's id means nothing on another device.

## Packages

Each gets a decision entry, and each sits behind a service with a fake for tests (FR-003):

| Package | For | Why this one |
|---|---|---|
| [flutter_contacts](https://pub.dev/packages/flutter_contacts) (MIT) | Contacts: events, relations, phones, read by id | Reads birthdays and anniversaries with or without a year, relations, and one contact by id; maintained, iOS and Android |
| [device_calendar_plus](https://pub.dev/packages/device_calendar_plus) (MIT) | Calendar: calendars and events with their recurrence | Maintained in 2026 and exposes the recurrence rule; `device_calendar` was last released in 2024 |
| [file_picker](https://pub.dev/packages/file_picker) (MIT) | From a file | The system document picker on both platforms |
| [archive](https://pub.dev/packages/archive) (MIT) | The `.datebook` zip | Pure Dart; allowed in `lib/domain/contract/` only |
| [characters](https://pub.dev/packages/characters) (Dart team) | Counting a name's length as people read it | Already in the app through Flutter; a direct dependency so the pure domain can use it (D85) |
| [url_launcher](https://pub.dev/packages/url_launcher) (Flutter team) | Call and Message | `tel:` and `sms:` |

The vCard, iCalendar and CSV readers are written here, small and pure, rather than taken from packages, because each needs the date rules in the [date and time guide](../../docs/guides/date-and-time.md#import-and-export-formats) and no package keeps a date without a year.

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/domain/contract/import_preview.dart` | domain | `ImportPreview` and `PreviewCard`: people, kind, date, label, ids when known, circles, photo bytes, and what was left out |
| `lib/domain/contract/datebook_reader.dart`, `vcard_reader.dart`, `ics_reader.dart`, `csv_reader.dart` | domain | One reader per format (FR-001) |
| `lib/domain/contract/contact_mapper.dart`, `calendar_mapper.dart` | domain | Contacts and Calendar values to preview cards |
| `lib/domain/contract/duplicates.dart` | domain | The likely-duplicate check, with `fold` |
| `lib/domain/contract/entry_rules.dart`, `content_lines.dart`, `event_titles.dart`, `import_plan.dart`, `read_import_file.dart` | domain | The date and name rules every reader applies, vCard and iCalendar lines, cards from event titles, preview cards to cards and circles, and choosing the reader by the file's extension |
| `lib/data/services/contacts/`, `calendar/`, `files/`, `phone/` | services | The packages, each behind an interface |
| `lib/data/repositories/card/` | repositories | `importCards`, one transaction |
| `lib/data/database/` | repositories | `people.contact_id`, schema version 2, its migration |
| `lib/ui/import/view_models/import_view_model.dart` | ui | Reading a source, the ticks, Add |
| `lib/ui/import/widgets/import_sheet.dart`, `preview_tile.dart`, `import_source_menu.dart` | ui | The preview, its tiles, and the choice of source |
| `lib/ui/settings/widgets/settings_screen.dart` | ui | Import above Export |
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | ui | The welcome card's Import from Contacts, the declined state, opened files |
| `lib/ui/core/ui/date_card.dart` | ui | Call and Message on the day |
| `lib/routing/routes.dart`, `router.dart` | routing | `/import` as a sheet, given the source and its preview |
| `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml` | platform | Purpose strings, the document type and UTType, intent filters, `tel` and `sms` queries |
| `test/fixtures/import/` | test | Apple, Google and Outlook vCards; Apple and Google Calendar `.ics`; Excel, Numbers and Google Sheets CSVs; `.datebook` files of version 1 and a newer one (FR-002) |

## Decisions

- **Five code pull requests**, each one logical change: (1) the readers, the preview and From a file; (2) opening files from outside Datebook; (3) Contacts, the welcome card and the declined state; (4) Calendar; (5) Call and Message with `contact_id`.
- **Settings gets Import.** The spec names Contacts, Calendar and files as sources but not where each starts after the first launch. Import sits above Export in Settings, as the two halves of moving dates in and out. Raised in this plan's pull request.
- **Contacts photos aren't imported.** The v1 plan lists dates only for Contacts, and photos would make the first import slow and large (C1). Raised in this plan's pull request.
- **The Birthdays calendar isn't offered** in Import from Calendar, because it only mirrors Contacts' birthdays and would make every one a duplicate "other" card.
- **Re-saved CSVs.** Numeric dates in the region's order are read, because Excel and Numbers rewrite ISO dates that way when a CSV is saved again.

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| FR-001, FR-002 | `test/domain/contract/vcard_reader_test.dart` | `'Apple Contacts: 1604 is no year, X-ABDATE anniversaries'`, `'Google Contacts: --12-10 is no year'`, `'Outlook 2.1: folded, quoted-printable names'` |
| Story 2.5 | `test/domain/contract/ics_reader_test.dart` | `'S2.5 29 February and BYMONTHDAY=-1 are 29 February'`, `'Apple and Google Calendar exports'`, `'not yearly or not all-day is left out and counted'` |
| FR-002 | `test/domain/contract/csv_reader_test.dart` | `'Excel, Numbers and Google Sheets CSVs'`, `'semicolons, a BOM and quotes'`, `'re-saved dates in the region order'` |
| Stories 2.2 to 2.4 | `test/domain/contract/datebook_reader_test.dart` | `'S2.2 ids are kept'`, `'S2.3 circles come with it'`, `'S2.4 a newer major version is refused with the app version'`, `'unknown fields are ignored, not refused'` |
| Story 1.2 | `test/domain/contract/duplicates_test.dart` | `'same kind, date and folded name is a likely duplicate'` |
| Story 1.4, 1.5 | `test/domain/contract/contact_mapper_test.dart` | `'S1.4 no year stays empty'`, `'S1.5 partners with the same anniversary share one card'` |
| Story 3.1 | `test/domain/contract/event_titles_test.dart` | `"S3.1 Mum's birthday and Sam & Leah's anniversary"`, `'S3.1 any other title is an other card named and labelled by it'` |
| Story 1.3 | `test/domain/contract/import_plan_test.dart` | `'a .datebook keeps ids, colours and photos, and restores circles'`, `'a circle whose people are all left out is not restored'` |
| Story 3.1 | `test/domain/contract/calendar_mapper_test.dart` | `'S3.1 yearly all-day events are other cards, once each'` |
| Story 1.3 | `test/data/repositories/card/card_repository_test.dart` | `'importCards writes everything in one transaction'`, `'a .datebook import updates by id'` |
| C3 | `test/data/database/migration_test.dart` | `'version 1 to 2 keeps every row and adds contact_id'` |
| Stories 1.1 to 1.3, 2.1 | `test/ui/import/widgets/import_sheet_test.dart` | `'012 a file opens its preview with every card ticked'`, `'012 a likely duplicate starts unticked'`, `'012 a tile toggles its tick'`, `'012 Add saves and shows the soonest card'`, `'012 an unreadable file says what Datebook reads'`, `'012 a cancelled pick stays in Settings'`; `'S1.1 the prompt shows only on tap'` with Contacts |
| Spec 008 story 2 | `test/ui/coming_up/widgets/coming_up_screen_test.dart` | `test/ui/import/widgets/import_contacts_test.dart`: `'008 S2.1 the welcome asks for Contacts only now, then shows the preview'`, `'008 S2.2 declining at the prompt does nothing more, and the welcome still offers both ways in'` |
| Story 4 | `test/ui/core/ui/date_card_test.dart` | `'S4.1 Call and Message on the day'`, `'S4.3 no number, no buttons'`, `'S4.4 none for In memory'`; `S4.2` in the screen test with a fake launcher |

## Risks

- Contacts and Calendar differ between iOS and Android and between account types (iCloud, Google, Exchange). The mappers are pure and fixture-tested, and the device check covers an iCloud and a Google account.
- Opening files from outside Datebook needs native setup on iOS (document types). The bridge needs no share extension, so `docs/setup.md` is unchanged (A29).
- A large Contacts list (thousands) must still preview quickly. The preview grid builds lazily, and reading runs off the UI isolate.
