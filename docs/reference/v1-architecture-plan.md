# Datebook — v1 architecture and setup plan

> **Reference document.** Written before the build, while the app was called Keepsake, and kept as the source the specs cite. Where it disagrees with `docs/constitution.md`, `docs/architecture/` or an accepted spec, those win. Change it only to fix a fact, in its own commit.

Dec 7, 2026 · @Yogi

## Summary

Datebook v1 is one Flutter app that keeps everything on the device and sends at most one notification a month.

- **Platform:** Flutter and Dart, one codebase for iPhone, iPad, Mac (running the iPad app) and Android.

- **Data:** stays on the device. No server, no account, no analytics.

- **Reminders:** one monthly digest, booked 12 months ahead. That uses 12 of the 64 alert slots iOS allows.

- **Import:** from Contacts and Calendar, converted to the Datebook data contract.

- **Export:** to vCard, iCalendar, CSV and Datebook's own format, readable by both apps on any platform.

- **Selection:** every import and export lets you pick or leave out individual cards.

- **Code:** a layered architecture with a pure-Dart core, built and tested first.

## Architecture

![Datebook v1 on Flutter · layers and dependencies](images/v1-architecture-diagram.png)

Datebook v1 on Flutter · layers and dependencies

The domain knows nothing about Flutter or the device, so the planner, mappers and contract can be tested in milliseconds and reused by a future web version.

## Code principles

The bar is the polish of apps like Monzo and Stripe. These eight habits are what make that level of consistency possible.

1.  **Layers with one direction.** Screens call application services, services call the domain, and data adapters implement domain interfaces. The domain is pure Dart, with no Flutter or plugin imports.

2.  **Ports and adapters.** Notifications, Contacts, Calendar, files and photos each sit behind an interface. Real adapters run on the device; fakes run in tests.

3.  **One-way data flow, immutable state.** Riverpod handles state and dependency injection; freezed generates immutable models.

4.  **A versioned data contract.** Treat the Datebook format like a public API: a schema version, additive changes only, unknown fields kept, and every migration tested.

5.  **A design system in code.** Tokens for colour, type, spacing, radius and motion, plus shared components (Card, Sphere, DateTile). Screens never hard-code a value.

6.  **Errors are values.** Boundaries return a Result type. Every failure shows the user something they can act on, and nothing fails silently.

7.  **Accessible and localisable from day one.** Text scaling, screen reader labels, reduced motion, strings in ARB files and dates formatted for the user's locale.

8.  **Tested, and checked on every push.** Unit tests for the domain, golden tests for the cards, integration tests on your devices. GitHub Actions runs strict analysis and all tests on every push.

## Project structure

Code is organised by feature, with one shared domain that every feature uses.

lib/  
core/ design tokens and components, Result, clock  
domain/ pure Dart: models, data contract, reminder planner, date maths  
features/  
cards/ Coming up stack, card editor, On the day  
circles/ circle stack, inside a circle, new circle, people picker (optional feature)  
import/ read source → map to contract → preview, pick or omit  
export/ pick cards → write the chosen format  
reminders/ scheduler service, monthly digest settings  
data/  
db/ drift tables and migrations (SQLite)  
adapters/ notifications, contacts, calendar, files, photos  
test/ unit and golden tests  
integration_test/ runs on your devices

Each feature folder holds its own screens and state. Only data/adapters touches platform plugins.

## Monthly reminders

The app sends one digest per month, and only for months that have dates in them. It books a rolling year ahead, so it uses at most 12 of the 64 alert slots iOS allows.

List\<Digest\> planDigests(List\<Occasion\> occasions, DateTime now, DigestSettings s);  
// Pure function: same input, same output. Fully unit-tested.

1.  **Group** every occasion's next date into its calendar month, for the next 12 months. A 29 February date falls on 28 February in other years.

2.  **Skip empty months.** No dates means no notification.

3.  **Time it** 7 days before the month begins, at 9:00 local time, so a date on the 2nd still gets a week's notice.

4.  **Write it** from the cards: "December: Mum turns 60 on the 10th, Arjun & Priya 10 years on the 14th, and 2 more."

5.  **Rebook** with a fixed id per month (digest-2027-01), so booking is idempotent. It runs on app open, after any card changes or import, and after a time zone change.

Because a year is always booked, nothing is missed even if the app isn't opened for months, and no background task is needed. The last booked digest adds one line: "Open Datebook to keep your reminders going."

On Android, digests use inexact scheduling, so the app never asks for the exact-alarm permission. A digest a few minutes late doesn't matter.

## Data model: circles are optional

A card needs a person and one date. Circles sit beside that, never under it, so someone who never groups anyone uses exactly the same app with one table left empty.

| Table          | Holds                                           | Notes                                         |
|----------------|-------------------------------------------------|-----------------------------------------------|
| people         | id, name, colour, photo, notes                  | The only thing a card needs                   |
| occasions      | id, personId, kind, month, day, year (optional) | One or more per person                        |
| circles        | id, name, colour, position                      | Empty for anyone who never groups             |
| circle_members | circleId, personId, position                    | A person can be in no circle, one, or several |

- The digest planner and the widgets read people and occasions only. Coming up adds one optional join to circle_members, just to draw the circle mark on a card; with zero circles the join returns nothing and no mark is drawn.

- Deleting a circle removes its membership rows only, never the people in it.

- Three domain use cases cover circles: createCircle(name, colour, memberIds), setMembers(circleId, personIds) and addToCircle(personId, circleId). Each is one transaction.

- A new card made from inside a circle saves the person, the date and the membership in one transaction.

- Import from Contacts or Calendar never creates circles. A Datebook file that carries circles restores them.

- Empty screens come from counts the database streams (no people, no circles), not from stored flags, so they can never go stale.

## Stacks, navigation and hints

The UX guide's decisions D54 to D62 map onto stock Flutter widgets, so nothing here is custom gesture code.

| Need                                            | Flutter building block                                              | Notes                                                                                                                                                                                                                                                                                                                 |
|-------------------------------------------------|---------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Cards that page one at a time between two piles | PageView with a custom transform per card                           | PageView supplies the paging, physics and screen-reader paging; each card's position, scale and depth is a pure function of the controller's page value (stacked behind when ahead, slid to the left pile when behind), so the layout can be unit-tested. The same value drives the page dots and the background tint |
| Platform feel at the ends                       | The platform's default scroll physics                               | Bouncing on iOS, the Material 3 stretch on Android; no looping, so the first and last cards are real ends                                                                                                                                                                                                             |
| Coming up \| Circles                            | CupertinoSlidingSegmentedControl on iOS, SegmentedButton on Android | One adaptive widget in core/ picks by platform                                                                                                                                                                                                                                                                        |
| Hold menu                                       | CupertinoContextMenu on iOS, a Material menu on Android             | Same four actions as the opened card                                                                                                                                                                                                                                                                                  |
| First-run nudge                                 | A one-off animateTo on the page controller                          | Runs once; a hint.pagingSeen flag in a small settings table stops it repeating                                                                                                                                                                                                                                        |
| Circle mark on a card                           | Card view model carries a list of (name, colour)                    | Filled by the optional join above; empty list draws nothing                                                                                                                                                                                                                                                           |

The closing card at the end of the stack is not data: the pager's item count is the number of cards plus one, and the last index draws it. Going back to today is a short riffle driven by one AnimationController (under 0.45s): a pure function of its value gives each dealt card its turn-in angle and depth, newest first, and on completion the pager jumpToPage(0)s and a single HapticFeedback.lightImpact() fires. Any touch stops the controller. Tapping Coming up while it is selected, and the iOS status-bar tap through PrimaryScrollController, call the same method.

The settings table is one key and one value per row. It also holds the digest time and on/off, which were already stored settings.

## Import and export

Every format goes through the same data contract, and every file or source opens as a preview of cards you can pick from or leave out.

| Format                                       | In / out | Opens in                                  | Carries                                                    |
|----------------------------------------------|----------|-------------------------------------------|------------------------------------------------------------|
| Datebook (.datebook, a zip of JSON + photos) | Both     | Datebook on iPhone, iPad, Mac and Android | Everything: people, dates, circles, colours, photos, notes |
| vCard (.vcf)                                 | Both     | Apple Contacts, Google Contacts, Outlook  | Names, birthdays, anniversaries, photos                    |
| iCalendar (.ics)                             | Both     | Apple Calendar, Google Calendar, Outlook  | One yearly all-day event per date                          |
| CSV                                          | Both     | Excel, Numbers, Google Sheets             | One row per date                                           |
| Contacts on the device                       | In       | —                                         | Birthdays and anniversary dates                            |
| Calendar on the device                       | In       | —                                         | Yearly recurring events                                    |

**Import:** read the source, map it to the contract, then show a preview. Every card starts ticked; likely duplicates (same name and date) start unticked. Saving is one database transaction, followed by a rebook of the digests.

**Export:** choose cards (all, by circle, or one by one), choose a format, then hand the file to the system share sheet.

The Datebook format, version 1:

{  
"format": "datebook",  
"schemaVersion": 1,  
"exportedAt": "2026-12-07T21:00:00Z",  
"circles": \[{ "id": "c-uuid", "name": "Family" }\],  
"people": \[{  
"id": "p-uuid",  
"name": "Mum",  
"colour": "peach",  
"photo": "photos/p-uuid.jpg",  
"circleIds": \["c-uuid"\],  
"occasions": \[{ "id": "o-uuid", "kind": "birthday", "month": 12, "day": 10, "year": 1966 }\]  
}\]  
}

Stable ids mean re-importing a file updates existing cards instead of duplicating them.

circles and circleIds are optional. A reader treats a missing field as an empty list, so a file from someone who never uses circles carries neither.

## To start

Two store accounts and four free tools on your Mac are all v1 needs.

- [ ] [Apple Developer Program](https://developer.apple.com/programs/enroll/): US\$99 a year

- [ ] [Google Play Console](https://support.google.com/googleplay/android-developer/answer/14151465): US\$25 once. New personal accounts need a closed test with 12 testers for 14 days, so recruit them early

- [ ] Install Flutter (stable), Xcode, Android Studio and VS Code with the Flutter extension; run flutter doctor until every check passes

- [ ] Run flutter create datebook and launch it on the iPhone, iPad and GrapheneOS phone

Core packages: flutter_riverpod, freezed, drift, flutter_local_notifications with timezone, flutter_contacts, device_calendar, image_picker, share_plus, file_picker and archive.

## Decisions from the pre-build review

These build changes follow from the choices made on 10 December 2026 (UX decision log D67 to D79). They take precedence over anything earlier in this plan.

| Topic               | Decision                                                                   | What changes in the build                                                                                                                                                                                                                                        |
|---------------------|----------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Notifications       | Digest 7 days before each month; optional day-before nudge, off by default | Schedule the next 12 digests plus any day-before nudges, never more than 64 pending on iOS, with text written in full. Reschedule on every add, edit, delete, import, launch, reboot and time-zone change. Inexact alarms on Android; no exact-alarm permission. |
| Date engine         | 29 February shows on 28 February in non-leap years                         | Occasions stored as optional year, month and day; next date computed in the device's local calendar.                                                                                                                                                             |
| Data model          | One card per occasion; shared anniversaries; "In memory" type              | New occasion_people join table (one occasion, one or more people); occasions.kind gains memorial. Export adds formatVersion 2 and the join.                                                                                                                      |
| Backup              | OS backup plus manual Export                                               | Database file in iOS Application Support, never Caches. Android allowBackup on, with data_extraction_rules.xml for Android 12+.                                                                                                                                  |
| Search and jump     | Pull-down search, month jump, position counter                             | A name index in memory; jumping uses jumpToPage, with the riffle limited to the last 8 cards.                                                                                                                                                                    |
| Layout              | Card sized from the safe area; centred deck on tablets and foldables       | Card geometry from MediaQuery and window size classes, capped at 430pt wide; inset-aware bottom bar (Android edge-to-edge is enforced at API 36).                                                                                                                |
| Widgets             | v1 on both platforms                                                       | WidgetKit (SwiftUI) and Android Glance read a small JSON snapshot of the next 10 occasions, written by the app after each change. The database stays in the app's own container.                                                                                 |
| Crash reports       | Store consoles only                                                        | No crash or analytics SDK. Privacy labels: "Data Not Collected".                                                                                                                                                                                                 |
| Business model      | Free; one-off unlock later                                                 | No purchases in v1. When added: one non-consumable in-app purchase with Restore.                                                                                                                                                                                 |
| Google Play account | Organisation if a D-U-N-S number arrives in time, otherwise personal       | Apply for the free D-U-N-S number now (up to 30 days). If publishing from a new personal account, start the 12-tester, 14-day closed test from the first stable build.                                                                                           |
| Haptics and look    | One soft tap on the riffle landing; Datebook's own visual language         | A small native channel prepares the iOS feedback generator when the riffle starts. No Liquid Glass packages.                                                                                                                                                     |

## Open decisions

- [x] Digest timing: 7 days before the month starts (recommended), or on the 1st?

- [x] Should the Home Screen widget carry the day-to-day countdown, so notifications can stay monthly?

- [ ] Include photos in vCard exports (larger files), or keep photos to the Datebook format only?

- [ ] Launch on iPhone and Android first, then iPad and Mac, or all four at once?

- [x] Final app name: Datebook (decided 14 December 2026; the app was called Keepsake while these documents were written).
