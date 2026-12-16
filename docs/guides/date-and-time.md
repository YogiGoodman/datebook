# Date and time guide

Dates are the product. A birthday shown a day early, a digest that never arrives, or an age that's off by one are the bugs that lose people's trust, and they are the most common one-star complaints about reminder apps ([pre-build review](../reference/pre-build-review.md)). This guide is the single reference for every piece of code that touches a date, a time, a time zone or a locale format. Constitution article **C4** makes it binding.

## The five rules

1. **An occasion is a calendar date, not an instant.** Store `(year?, month, day)`. Never store a `DateTime`, a timestamp or a time zone for a birthday.
2. **"Today" is the device's local calendar date, read from the injected `Clock`.** Nothing outside `lib/utils/clock.dart` calls `DateTime.now()`.
3. **Count days with calendar arithmetic, never with `Duration`.** A local day isn't always 24 hours.
4. **A reminder's time is a local wall-clock time.** It becomes an instant only inside the notification service, at the moment of booking, in the zone the device is in then.
5. **Format for the person's locale, always.** No hand-built date strings, ordinals or lists.

## Vocabulary

| Term | Meaning | Datebook type |
|---|---|---|
| Calendar date | A day on the Gregorian calendar with no time or zone: 10 December 1966 | `LocalDate` |
| Yearly date | A month and day that repeats, with an optional starting year | `Occasion.month`, `.day`, `.year` |
| Wall-clock time | A time on a local clock: 09:00 | `LocalDateTime` (a `LocalDate` plus hour and minute) |
| Instant | One exact moment, the same everywhere: 2027-01-25T03:30:00Z | `DateTime` in UTC, or `TZDateTime` |
| Time zone | A region's rules for turning instants into wall-clock times, including daylight saving: `Europe/London` | IANA id string |
| Offset | The difference from UTC at one instant: +05:30. Not a time zone | never stored |

## What each value is

| Value | Kind | Stored as | Rule |
|---|---|---|---|
| Birthday, anniversary, "In memory" day | Yearly date | `month`, `day`, nullable `year` | Rule 1 |
| Today | Calendar date | never stored | `LocalDate.fromDateTime(clock.now())` |
| Next occurrence | Calendar date | never stored | [Next occurrence](#next-occurrence) |
| Digest and nudge fire time | Wall-clock time | computed | Rule 4 |
| Digest time setting | Wall-clock time | `settings.digest.time` as `HH:mm` | 24-hour in storage, locale format on screen |
| Booked notification | Instant | held by the OS | Made by `NotificationServiceLocal` only |
| `exportedAt` in a `.datebook` file | Instant | ISO 8601 in UTC with `Z` | The only instant Datebook writes |

## Types and banned patterns

`lib/domain/dates/` holds two value types and the rules. They are pure Dart and fully unit-tested.

- `LocalDate(year, month, day)`: comparable, with `addDays(n)` and `daysUntil(other)`.
- `LocalDateTime(date, hour, minute)`: comparable; no zone.
- `Clock` (`lib/utils/clock.dart`): `DateTime now()`. `SystemClock` in the app, `FixedClock` in tests.

| Never | Why | Instead |
|---|---|---|
| `DateTime.now()` outside `SystemClock` | Untestable, and hides which code depends on time | Inject `Clock` |
| `date.add(Duration(days: 1))` on a local `DateTime` | Adds 24 hours, which lands on the wrong day across a daylight saving change; the [Dart docs](https://api.dart.dev/dart-core/DateTime-class.html) warn that days between local midnights may not be whole multiples of 24 hours | `LocalDate.addDays(1)`, which uses `DateTime.utc(y, m, d + 1)` and normalises |
| `a.difference(b).inDays` on local `DateTime`s | Same problem: 23-hour days round down | `LocalDate.daysUntil`, which compares UTC midnights |
| `DateTime.parse('2026-12-10')` for an occasion | Creates a local midnight instant, tied to a zone | Parse into `LocalDate` |
| Storing an offset like `+05:30` | Offsets change with daylight saving and law | Store an IANA zone id, only where one is needed |
| `'${d.day}/${d.month}'` or `'${n}th'` | Wrong order and wrong words in most locales | `intl` formats and ARB messages |

`test/architecture_test.dart` fails the build if `DateTime.now(` appears anywhere in `lib/` except `lib/utils/clock.dart`.

## Calendar rules

### Next occurrence

For a yearly date `(month, day)` and today `t`:

1. Let `this` be the date in `t.year`, applying the 29 February rule.
2. If `this` is on or after `t`, it's the next occurrence. Otherwise use the date in `t.year + 1`, with the same rule.

"On the day" means the next occurrence equals today. A card for today shows "Today", not "in 365 days".

### 29 February

A 29 February date falls on **28 February in non-leap years**, for display, ordering, "Today" and reminders ([D71](../reference/ux-decision-log.md#decision-log)). Leap years are every fourth year, except centuries not divisible by 400 (so 2100 is not a leap year, and 2000 was).

Validation: 29 February is allowed with no year, or with a year that is a leap year. With a non-leap year it is rejected at input.

### Days in a month

Any day past the end of a month (only possible from bad imported data) clamps to the month's last day, by the same rule as 29 February. Input never allows it.

### Ages and years

- Count = occurrence year minus the occasion's year. Show it only when the year is known and the count is at least 1.
- Birthdays read "turns 60"; anniversaries read "10 years"; "In memory" days **never show a number or celebratory words** ([D70](../reference/ux-decision-log.md#decision-log)).
- The count is for the occurrence being shown, not for today. A card for 10 January, seen on 20 December, already says "turns 60".

### Countdown

"In 3 days" is `today.daysUntil(nextOccurrence)`. It changes at local midnight, not 24 hours after something.

### When the day changes while the app is open

The app re-reads today when it resumes and at the next local midnight while it's in the foreground (a timer set from the clock, reset on resume). Coming up, the "Today" card and countdowns update without a restart.

## Reminders and time zones

### How a reminder time becomes an instant

The reminder planner works in local wall-clock time only: a digest for January fires at `LocalDateTime(25 December, 09:00)`. `NotificationServiceLocal` converts it with the [`timezone`](https://pub.dev/packages/timezone) package:

1. Read the device's IANA zone (`flutter_timezone`) and set `tz.local` to it.
2. Build `TZDateTime(tz.local, y, m, d, h, min)`.
3. Book it with `zonedSchedule`.

### Daylight saving

- Calendar dates are never affected by daylight saving.
- Reminders default to 09:00. Every current daylight saving transition happens well before that, but the person can change the time, so the service must handle both edge cases:
  - **A time that doesn't exist** (clocks jump forward past it): book the first valid instant after it, the end of the gap. `TZDateTime` alone shifts by the gap's length (02:30 becomes 03:30), so `bookingTime` in `notification_service_local.dart` corrects it. Tested for `America/New_York` at 02:30 on 14 March 2027 (booked 03:00) and `Australia/Lord_Howe`'s half-hour gap.
  - **A time that happens twice** (clocks fall back): book the first one. `TZDateTime` alone picks the second, so `bookingTime` corrects that too. Tested for `Europe/London` at 01:30 on 31 October 2027 (booked 00:30 UTC).

### Time zone changes and travel

- **Dates don't move with you.** Mum's birthday is 10 December wherever you are. Datebook shows and reminds by the device's own calendar, not the other person's zone.
- **Reminders follow you.** The app rebooks every reminder on every start and every resume. Rebooking reads the current zone, so after a trip the next digest still arrives at 09:00 local time.
- **Known limit.** If you fly to another zone and don't open the app before a reminder is due, that one reminder fires at 09:00 in the zone it was booked in. This is accepted: a digest a week ahead loses nothing by arriving at an odd hour. A native time-zone-change receiver would fix it and is out of scope until device testing shows a real problem (C1).
- **Clock changed by hand.** Rebooking on resume corrects any drift once the app is opened.

### Platform limits that shape the design

| Limit | Platform | What Datebook does | Source |
|---|---|---|---|
| At most 64 pending local notifications | iOS | Never books more than 64: up to 12 digests first, then nudges, earliest first | [Apple developer forums](https://developer.apple.com/forums/thread/811171) |
| Exact alarms denied by default | Android 14+ | Inexact `inexactAllowWhileIdle` alarms; no exact-alarm permission | [Android 14 behaviour change](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms) |
| Scheduled alarms cleared on reboot | Android | The plugin's boot receiver restores them | [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) |
| Bookings dropped without permission | iOS | Booking never asks; the plugin reports success but iOS keeps nothing until notifications are allowed, so granting permission rebooks at once (spec 007) | [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) |
| Notification text fixed at booking | iOS and Android | Text is written in full at booking and rebooked after every change | [Pre-build review](../reference/pre-build-review.md) |

## Locale and formatting

v1 ships in English and must be ready for every other language from day one (C9). All formatting goes through the device locale (`Localizations.localeOf(context)`), [`intl`](https://pub.dev/packages/intl) and ARB messages ([Flutter internationalisation guide](https://docs.flutter.dev/ui/internationalization)).

| Need | Use | English (UK) | English (US) |
|---|---|---|---|
| A day in a month | `DateFormat.MMMMd(locale)` | 10 December | December 10 |
| A full date | `DateFormat.yMMMMd(locale)` | 10 December 1966 | December 10, 1966 |
| Month name (digest title) | `DateFormat.MMMM(locale)` | December | December |
| Short weekday | `DateFormat.E(locale)` | Thu | Thu |
| Short day and month (All dates) | `DateFormat.MMMd(locale)` | 10 Dec | Dec 10 |
| Month heading (All dates) | `DateFormat.MMMM(locale)`, or `yMMMM` once the year turns | December, January 2028 | December, January 2028 |
| Digest time on screen | `MaterialLocalizations.formatTimeOfDay` with `MediaQuery.alwaysUse24HourFormatOf` | 09:00 | 9:00 AM |
| Counts and ages | ICU plural in the ARB message | 1 year, 10 years | same |

### Words around dates

- **No ordinals.** "On the 10th" can't be translated by format alone, and Flutter's ARB tooling has no ordinal rule. Digests say "on 10 December" with `DateFormat.MMMMd`. This replaces the "on the 10th" wording in the [UX decision log](../reference/ux-decision-log.md#notifications), for localisation.
- **Whole sentences per message.** A line such as "Mum turns 60 on 10 December" is one ARB message with placeholders, never fragments joined in code. Each occasion kind has its own message.
- **Names and lists.** "Sam & Leah", "A, B and C" and "A, B and 2 more" are ARB messages too, so each language can order them its own way.

### Calendars

v1 supports the Gregorian calendar only. Lunar and Hindu calendar dates (for example a birthday by tithi) move against the Gregorian calendar every year and are out of scope. The data model and file format leave room to add an optional `calendar` field later without breaking anything (C3).

## Import and export formats

Every format must round-trip a date with no year and a 29 February date.

| Format | Date with a year | Date with no year | 29 February | Source |
|---|---|---|---|---|
| `.datebook` | `"month": 12, "day": 10, "year": 1966` | `year` omitted | `"month": 2, "day": 29` | [Data model](../architecture/data-model.md#the-datebook-file) |
| vCard 4 (`BDAY`, `ANNIVERSARY`) | `19661210` | `--1210` | `--0229` | [RFC 6350 §6.2.5](https://www.rfc-editor.org/rfc/rfc6350#section-6.2.5) |
| vCard from Apple Contacts | as above | Year `1604` with `X-APPLE-OMIT-YEAR=1604`; treat as no year | as above | Import fixture required |
| iCalendar | All-day `DTSTART;VALUE=DATE` with `RRULE:FREQ=YEARLY` | Use the next occurrence's year as `DTSTART` | `RRULE:FREQ=YEARLY;BYMONTH=2;BYMONTHDAY=-1`, because RFC 5545 says recurrences on invalid dates are skipped, so a plain yearly 29 February would fire only in leap years | [RFC 5545 §3.3.10](https://www.rfc-editor.org/rfc/rfc5545#section-3.3.10) |
| CSV | `1966-12-10` | `--12-10` | `--02-29` | ISO 8601 |

## Testing dates

- Every test that needs "now" uses `FixedClock`. A test that passes only on some days is a bug.
- `test/domain/dates/` walks every start day from 1 January 2024 to 31 December 2032 against every month and day of the year, including 29 February, and checks each next occurrence against an independent oracle.
- Reminder booking is tested with the `timezone` database in these zones, chosen for their edge cases:

| Zone | Why |
|---|---|
| `Pacific/Kiritimati` | UTC+14, first to reach a new day |
| `Pacific/Pago_Pago` | UTC−11, among the last |
| `Asia/Kolkata` | +05:30, half-hour offset, no daylight saving |
| `Asia/Kathmandu` | +05:45, quarter-hour offset |
| `America/New_York` | Northern daylight saving, transitions at 02:00 |
| `Europe/London` | Daylight saving at 01:00, and the repeated hour |
| `America/Santiago` | Southern hemisphere daylight saving |
| `Australia/Lord_Howe` | Half-hour daylight saving shift |

- Continuous integration runs the full test suite three times, with the process time zone set to `UTC`, `Pacific/Kiritimati` and `America/Los_Angeles` (`TZ=...`), so code that accidentally depends on the machine's zone fails.
- On real devices, before each release, check the pending notification list after: adding, editing and deleting a card; an import; a reboot; changing the time zone; changing the clock by hand; and a daylight saving change ([pre-build review](../reference/pre-build-review.md)).

## Review checklist

- [ ] No `DateTime.now()`, `Duration(days: …)` on dates, or `.inDays` on local times.
- [ ] Occasions stay `(year?, month, day)` from input to database to export.
- [ ] 29 February and a missing year are covered by a test.
- [ ] Anything shown to the person is formatted by locale and comes from an ARB message.
- [ ] Reminder changes are tested in at least one daylight saving zone and one fractional-offset zone.
