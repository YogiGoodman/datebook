# 013. Export: plan

**Spec:** [spec.md](spec.md)

## Approach

Export is import run backwards, and it reuses import's pieces wherever it can. A format turns the cards the person ticked into one file, and the system share sheet takes it from there (journey 8). The writers are pure, so every format is round-trip tested against spec 012's readers.

**Writers** (FR-001) are pure functions in `lib/domain/contract/`, from an `ExportSet` (the ticked occasions, their people, the circles those people are in, photo bytes for `.datebook`, and today's date) to bytes. Each follows the [date and time guide](../../docs/guides/date-and-time.md#import-and-export-formats):

- **`.datebook`** (story 1): a zip of `datebook.json` at the newest `formatVersion` and `photos/<person id>.<ext>`, as the [data model](../../docs/architecture/data-model.md#the-datebook-file) says. Ids, colours, notes, labels and `remindDayBefore` are kept. Photos go in only when Include photos is on (FR-003). A circle keeps only the exported people, and a circle left with none isn't written. `exportedAt` is the clock's instant in UTC with `Z`, the only instant in the file (FR-002).
- **vCard 4** (story 2.1): one `BEGIN:VCARD` per person with `FN`, `N`, `BDAY` and `ANNIVERSARY`, dates as `19661210` or `--1210`, lines folded at 75 octets and text escaped as RFC 6350 says. A shared anniversary goes on both people's vCards. vCard has no field for "In memory" or other days, so those are left out, and the sheet says how many (below). It never carries photos (FR-003).
- **iCalendar** (story 2.2): one `VEVENT` per occasion, all-day (`DTSTART;VALUE=DATE`), `RRULE:FREQ=YEARLY`, and `BYMONTH=2;BYMONTHDAY=-1` for 29 February. `DTSTART` is the first occurrence when the year is known, otherwise the next occurrence from today. The `SUMMARY` is written the way spec 012's title rule reads it back: "Mum's birthday", "Sam & Leah's anniversary", "In memory of Grandad", and "Sam's graduation" for an other day labelled Graduation. Birthdays, anniversaries and "In memory" days come back as the same cards; an other day comes back as an other day named and labelled by its title, as Calendar has no field for the person. `UID` is the occasion's id, so a calendar app updates the event when the file is imported again. `DTSTAMP` is `exportedAt` in UTC.
- **CSV** (story 2.3): a header row and one row per occasion with `name, kind, date, label, circles`, dates as `YYYY-MM-DD` or `--MM-DD`, fields quoted when they hold a comma, quote or line break, and a byte-order mark so Excel reads UTF-8 names. A couple's names are written "Sam & Leah", and circles are joined with "; ".

**The flow** (journey 8):

1. **Settings, Export** opens the format choice ("Choose how to export your dates."), the same control as Import's sources: an action sheet on iOS and a modal bottom sheet on Android (D86, D90). Each format has a plain name and one line on what it's for: Datebook backup, "Everything, to restore on another device"; Contact cards (vCard), "Birthdays and anniversaries for Contacts"; Calendar file (.ics), "Every date as a yearly event for Calendar"; Spreadsheet (CSV), "A table for Numbers, Excel or Sheets".
2. **The card grid** is import's preview sheet with export's words: ✕, the format's name as its title ("Contact cards (vCard)"), as Import's "From a file", Select all or Select none, the same tiles, everything ticked. A row of circle filters sits above the grid when there are circles: All, then each circle. Choosing a circle ticks only its cards; All ticks everything; a tile still ticks and unticks with the selection haptic (story 3). The bottom bar says "24 of 26 selected" with **Export 24 cards**, dimmed at none. For vCard, "3 In memory or other days aren't in vCard files" sits under the grid when there are any. For Datebook, an **Include photos** switch sits above the bottom bar, off at first, with the line "Photos go wherever you send this file." It resets each time, so sending photos is always a choice made then (FR-003).
3. **Export** writes the file to the temporary folder as `datebook-YYYY-MM-DD.<ext>` (today's local date) and opens the system share sheet with it. On iPad the share sheet points at the Export button. When the share sheet closes the export sheet stays, so another format can follow; ✕ closes it.

## Packages

| Package | For | Why this one |
|---|---|---|
| [share_plus](https://pub.dev/packages/share_plus) (BSD-3, Flutter Community) | The system share sheet with a file | The standard plugin for `UIActivityViewController` and Android's share intent, 13.3 in October 2026; maintained, iOS, iPadOS, macOS and Android |

It sits behind `ShareService` in `lib/data/services/share/`, with a fake for tests, and gets decision A30. `archive` (A27) already writes zips, and `path_provider` gives the temporary folder.

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/domain/contract/export_set.dart` | domain | `ExportSet` and the choice of format |
| `lib/domain/contract/datebook_writer.dart`, `vcard_writer.dart`, `ics_writer.dart`, `csv_writer.dart` | domain | One writer per format (FR-001) |
| `lib/domain/contract/content_lines.dart` | domain | Folding and escaping for vCard and iCalendar, next to the unfolding the readers use |
| `lib/domain/contract/csv_reader.dart`, `event_titles.dart` | domain | "Sam & Leah" on a CSV anniversary row is a couple, and "In memory of Grandad" is a memorial, so files round-trip (spec 012 changes, below) |
| `lib/data/services/share/` | services | `ShareService` over share_plus |
| `lib/data/repositories/photos/photo_repository.dart` | repositories | `read`, a stored photo's bytes for Include photos |
| `lib/domain/contract/write_export_file.dart` | domain | The writer for a format |
| `lib/ui/export/view_models/export_view_model.dart` | ui | The cards soonest first, the ticks, the circle filter, Include photos, and the `ExportSet` from the cards, circles and photos it already watches |
| `lib/ui/export/widgets/export_sheet.dart`, `export_format_menu.dart` | ui | The grid sheet and the format choice, built from import's tiles and sheet parts |
| `lib/ui/core/ui/pick_sheet.dart`, `preview_tile.dart` | ui | The top bar, the tile grid and the bottom bar, moved from Import so both sheets use them |
| `lib/ui/settings/widgets/settings_screen.dart` | ui | The Export row opens the format choice |
| `lib/routing/routes.dart`, `router.dart` | routing | `/export` as a sheet, given the format |

## Decisions

- **Three code pull requests**, each one logical change: (1) the writers with round-trip tests; (2) share_plus, the export sheet with Include photos, and Settings.
- **The grid is import's preview.** The same tiles, ticks, count and bar, so the two halves of moving dates feel the same (HIG consistency; D103).
- **Circle filters as chips** above the grid, as Mail and Photos filter a collection in place ([HIG Collections](https://developer.apple.com/design/human-interface-guidelines/collections), [M3 filter chips](https://m3.material.io/components/chips/guidelines)). One is chosen at a time; ticks after that are the person's own. A chosen chip shows only by its fill, with no check mark, so the chips keep their width and don't jump (owner, 17 December 2026; M3 makes the filter chip's check mark optional).
- **vCard leaves out "In memory" and other days**, because vCard 4 has fields only for birthday and anniversary (RFC 6350 §6.2.5, §6.2.6), and says how many it left out.
- **iCalendar titles match the import rule**, so a `.ics` from Datebook comes back as the same cards. The rule learns "In memory of …" as a memorial (a spec 012 change, raised in this plan's pull request).
- **The CSV reader learns couples.** It writes "Sam & Leah" for a shared anniversary; spec 012's reader now reads such a name on an anniversary row as two people, as its title rule already does. A change to spec 012, raised in this plan's pull request.
- **Photos only on request** (FR-003). A switch in the sheet rather than an alert after Export: the choice is in view before the file is made, and an alert after every tap would interrupt the common case ([HIG Alerts](https://developer.apple.com/design/human-interface-guidelines/alerts): use alerts sparingly). Off at first, so nothing personal leaves the device unless the person asks (C2). The owner asked for a confirmation before photos go out on 17 December 2026.
- **No export reminders** (D69).

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| Story 1, FR-001, FR-002 | `test/domain/contract/datebook_writer_test.dart` | `'S1.2 round-trips every person, date, circle, colour, photo and note with the same ids'`, `'FR-002 exportedAt is UTC with Z'`, `'a circle keeps only exported people'` |
| Story 2.1 | `test/domain/contract/vcard_writer_test.dart` | `'S2.1 one vCard 4 per person, --MMDD with no year'`, `'a shared anniversary is on both vCards'`, `'In memory and other days are left out and counted'`, `'round-trips through the vCard reader'`, `'long names fold, commas and semicolons escape'` |
| Story 2.2 | `test/domain/contract/ics_writer_test.dart` | `'S2.2 one yearly all-day event per date'`, `'S2.2 29 February is BYMONTH=2;BYMONTHDAY=-1'`, `'no year starts at the next occurrence'`, `'round-trips through the iCalendar reader'`, `'In memory of is a memorial'` |
| Story 2.3 | `test/domain/contract/csv_writer_test.dart` | `'S2.3 one row per date, YYYY-MM-DD or --MM-DD'`, `'quotes, commas and a BOM'`, `'round-trips through the CSV reader, couples too'` |
| Story 3 | `test/ui/export/widgets/export_sheet_test.dart` | `'013 the grid opens with everything ticked'`, `'S3.1 a circle filter ticks only its cards'`, `'S1.1 Export shares datebook-YYYY-MM-DD.datebook'`, `'013 vCard says how many days it leaves out'`, `'FR-003 photos go only with Include photos on'` |
| Journey 8 | `test/ui/export/widgets/export_sheet_test.dart`, `test/ui/settings/widgets/settings_screen_test.dart` | `'013 Export opens the formats, each with its line'`, `'013 Select none dims Export'`; `'S2.1 Export and the backup line'` |

## Risks

- **iPad share sheets** need a source rectangle or they crash; the sheet passes the Export button's rectangle, and the device check covers iPad.
- **Large `.datebook` files**: photos are already resized when picked (spec 007), so a few hundred people stay a few megabytes. Writing runs on the main isolate: a few hundred cards write in milliseconds; if a device check shows a stutter with photos, it moves to `Isolate.run`.
- **Excel and CSV**: Excel opens UTF-8 only with a byte-order mark, so the writer adds one; the reader already skips it.
