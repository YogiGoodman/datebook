# 004. Reminders

**Status:** Built (iPhone checked 15 December 2026; Android check left) · **Milestone:** M2 · **Depends on:** 002, 003

One quiet note a week before each month that has dates in it, saying who and what, plus a nudge the day before, on for everyone unless the person turned it off when notifications were explained, and changeable on every card (C11, A34). A full year is booked ahead with the operating system, so nothing is missed even if the app isn't opened for months, and the app never runs in the background. Rules come from [D33](../../docs/reference/ux-decision-log.md#decision-log), [D67](../../docs/reference/ux-decision-log.md#decision-log), [D68](../../docs/reference/ux-decision-log.md#decision-log), the [v1 plan](../../docs/reference/v1-architecture-plan.md#monthly-reminders) and the [date and time guide](../../docs/guides/date-and-time.md#reminders-and-time-zones).

Asking for notification permission belongs to the card editor (spec 007), and the digest switch and time to settings (spec 009). This spec books whatever the permission and settings allow.

## User stories

### Story 1: A week's notice for every month with dates (P1)

**Why P1:** it is the product's promise.

**Independent test:** planner unit tests with a fixed "now".

**Acceptance scenarios**

1. **Given** now is 14 December 2026 12:00 and a birthday on 2 March, **when** reminders are planned, **then** one digest for March is planned for 22 February 2027 at 09:00 local time.
2. **Given** now is 14 December 2026, **when** reminders are planned for dates in every month, **then** digests are planned for January to December 2027 (December 2026's digest went out on 24 November).
3. **Given** now is 20 December 2026 09:00 and a date on 1 January, **when** reminders are planned, **then** January 2027's digest is planned for 25 December 2026 at 09:00.
4. **Given** dates only in June, **when** reminders are planned, **then** only June's digest is planned.

### Story 2: The digest says who, in full (P1)

**Acceptance scenarios** (English, UK locale)

1. **Given** January has Mum (born 1967) on the 10th, Arjun & Priya (married 2017) on the 14th, Sam on the 20th and Leah on the 25th, **when** the digest is written, **then** its title is "January" and its body is "Mum turns 60 on 10 January, Arjun & Priya 10 years on 14 January, and 2 more."
2. **Given** a month with two dates, **when** the digest is written, **then** the body names both: "A and B."
3. **Given** a month with three dates, **when** the digest is written, **then** the body names all three: "A, B and C."
4. **Given** an "In memory" date for Grandad on 3 April with a year, **when** April's digest is written, **then** it reads "Remembering Grandad on 3 April." with no number.
5. **Given** a 29 February birthday (born 1980), **when** February 2027's digest is written, **then** it reads "Mum turns 47 on 28 February."
6. **Given** the last digest that is booked, **when** it is written, **then** it ends "Open Datebook to keep your reminders going." and no other digest does.

### Story 3: Reminders stay in step with the cards (P1)

**Acceptance scenarios**

1. **Given** booked reminders, **when** a card is added, edited or deleted, **then** the pending notifications match a fresh plan within one second.
2. **Given** booked reminders, **when** the app starts or resumes, **then** it rebooks, reading the current time zone.
3. **Given** a month whose only date was deleted, **when** reminders are rebooked, **then** that month's digest is no longer pending.
4. **Given** the same cards and the same now, **when** rebooking runs twice, **then** the pending notifications are identical (booking is idempotent).

### Story 4: Never more than iOS allows (P1)

**Acceptance scenarios**

1. **Given** 80 cards with nudges on, spread across every month, **when** reminders are planned, **then** exactly 64 are planned, all 12 digests among them, and the nudges kept are the earliest.

### Story 5: A nudge the day before (P2)

**Acceptance scenarios**

1. **Given** Ana has the day-before nudge on and a birthday on 1 January, **when** reminders are planned on 14 December 2026, **then** a nudge is planned for 31 December 2026 at 09:00 with title "Tomorrow" and body "Ana's birthday is tomorrow."
2. **Given** Ben has the nudge off, **when** reminders are planned, **then** no nudge is planned for Ben.
3. **Given** a shared anniversary where either person has the nudge on, **when** reminders are planned, **then** one nudge is planned for the card.

### Story 6: The digest can be turned off (P2)

**Acceptance scenarios**

1. **Given** the digest is off and Ana's nudge is on, **when** reminders are planned, **then** only Ana's nudges are planned.

### Story 7: A tap opens the right place (P2)

**Acceptance scenarios**

1. **Given** January 2027's digest, **when** it is tapped, **then** the app opens to `/coming-up?month=2027-01`.
2. **Given** a nudge for a card, **when** it is tapped, **then** the app opens to `/coming-up?card=<occasion id>`.

## Edge cases

- The person changes the digest time to one that doesn't exist on a daylight saving day: booked at the first valid instant after it.
- No notification permission: booking still runs (the OS holds them silently on iOS, and Android drops them); nothing errors.
- Hundreds of cards in one month: the digest still names two and counts the rest.
- Rebook requests arriving while a rebook runs collapse into one more run afterwards.

## Requirements

- **FR-001**: `planReminders(cards, now, settings)` MUST be a pure function returning reminders sorted by fire time.
- **FR-002**: Digests MUST fire `leadDays` (7) days before the first of their month at the digest time, only for months with at least one occasion, for the first 12 months whose digest time is still ahead.
- **FR-003**: Each reminder MUST have a stable key and notification id: digests `digest-YYYY-MM` with id `YYYYMM`; nudges `nudge-<occasionId>-<YYYY-MM-DD>` with a 32-bit FNV-1a id at or above 2^30.
- **FR-004**: Digest lines MUST be ordered by day, then by names, and the body MUST name at most two lines followed by a count of the rest when there are four or more.
- **FR-005**: Text MUST come from the localised `ReminderCopy` (A18), with dates formatted by `DateFormat.MMMMd` in the device locale and no ordinals ([date and time guide](../../docs/guides/date-and-time.md#words-around-dates)).
- **FR-006**: The plan MUST never exceed `maxPending` (64): all digests first, then nudges in fire-time order.
- **FR-007**: Nudges MUST fire at the digest time on the day before each occurrence within the digest horizon, for cards where any person has `remindDayBefore`.
- **FR-008**: `NotificationService.replaceAll` MUST cancel pending notifications that aren't in the plan and book every planned one, converting local times with the current IANA zone at booking time.
- **FR-009**: Android MUST use inexact `inexactAllowWhileIdle` scheduling and MUST NOT declare `SCHEDULE_EXACT_ALARM` or `USE_EXACT_ALARM` (A7). It MUST declare `RECEIVE_BOOT_COMPLETED` and the plugin's boot receiver.
- **FR-010**: Android MUST use one channel, "Monthly digest", at default importance; iOS uses the active interruption level and the thread "digest" ([D34](../../docs/reference/ux-decision-log.md#decision-log)).
- **FR-011**: `RebookReminders` MUST run on app start, on resume, after any change to cards or reminder settings, and after an import; concurrent requests MUST coalesce.
- **FR-012**: Initialising notifications MUST NOT ask for permission (D32).
- **FR-013**: The payload MUST be a route path (A6).

## Success criteria

- **SC-001**: Every planner rule has a unit test, and every line and branch of `lib/domain/reminders/` is covered.
- **SC-002**: On a real iPhone and a real Android phone, the pending list matches the plan after add, edit, delete, reboot, a time zone change and a manual clock change.
- **SC-003**: A rebook of 64 reminders completes in under 500ms on the slowest test device.

## Out of scope

- The permission prompt and its explanation card (spec 007).
- Settings screens for the digest (spec 009).
- Positioning the stack on the month or card from a payload (spec 005).
