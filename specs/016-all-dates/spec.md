# 016. All dates

**Status:** Built; device check left · **Milestone:** M4 · **Depends on:** 005, 010, 011

The whole year at a glance: a calendar button in Coming up's bottom bar opens every coming date, grouped by month, as people rather than cards. Coming up shows one date at a time; this shows them all, so the person can see a busy month coming, or check who's in March, without swiping through the stack. The owner asked for it on 16 December 2026 and chose this design the same day, after six rounds of mockups (D115).

## User stories

### Story 1: See the year (P1)

The person taps the calendar button and sees everyone's next date for the coming twelve months, a month at a time, with how far away each is.

**Why P1:** it is the feature.

**Independent test:** with cards in three months, tap the calendar button and check the months, rows and countdowns against the cards.

**Acceptance scenarios**

1. **Given** Coming up with cards, **when** the calendar button in the bottom bar is tapped, **then** All dates opens as a sheet with "All dates" and Close (✕, as in Settings; D96), starting at the current month.
2. **Given** All dates, **when** it shows, **then** the dates are grouped by month for the next 12 months, soonest first, each month under a small heading such as "JANUARY 2027"; months with no dates are left out.
3. **Given** a month, **when** it shows, **then** its dates sit in one rounded group, one row each: the face with a thin gap and a ring in the card's colour, the name or the couple's names, one line such as "Turns 61 · 12 Jan · Tue" ("Birthday" when the year is unknown, "Anniversary", "In memory" or the label), and the countdown ("Tomorrow", "8 days") in a capsule in the card's colour.
4. **Given** today's date, **when** All dates shows, **then** its row says "Today".

### Story 2: Go to a date (P1)

From the year, the person taps someone and lands on their card.

**Why P1:** the overview is only useful if it leads somewhere.

**Independent test:** tap a row in May and check that Coming up shows that card in front.

**Acceptance scenarios**

1. **Given** All dates, **when** a row is tapped, **then** the sheet closes and the Coming up stack moves to that card, as a search result does (spec 011).
2. **Given** All dates, **when** Close or Android back is used, **then** it closes and the stack stays where it was. It closes as Settings does, which has no swipe down.

## Edge cases

- No cards: the calendar button is hidden, as Search is, because the welcome card is the only thing to see.
- A person with two dates (a birthday and an "other" day) has two rows, each labelled, as on their cards (D70).
- A couple's row shows their card's face, both initials on one sphere, and both names, as in the approved mockup (owner's third review).
- 29 February in a common year shows on 28 February, as everywhere (C4).
- Large text: the line under the name wraps. From the first accessibility size the countdown capsule moves under the line, so the names keep the row's width.
- A date today shows "Today" and sits first.

## Requirements

- **FR-001**: Coming up's bottom bar MUST have a calendar button between the counter and Search: the SF Symbol `calendar` on iOS and Material's `calendar_month` on Android, labelled "All dates" for screen readers and as its tooltip (source: owner, 16 December 2026; [HIG Toolbars: "Prefer simple, recognizable symbols"](https://developer.apple.com/design/human-interface-guidelines/toolbars)).
- **FR-002**: All dates MUST show the same dates as Coming up, in the same order, grouped by calendar month; no new table or query (C1).
- **FR-003**: The rows MUST use the grouped list style: a section header per month and the month's rows in one inset group (source: [HIG Lists and tables: "Prefer displaying text in a list or table", the grouped style "uses headers… to separate groups"](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables); [M3 lists](https://m3.material.io/components/lists/guidelines)).
- **FR-004**: The card's colour MUST mark the person (the ring and the countdown capsule), not fill the row (D115).
- **FR-005**: Each row MUST read as one element: "Mum, turns 61, Tuesday 12 January, in 8 days", with a button trait; each month heading MUST be a header (WCAG 1.3.1).
- **FR-006**: Every colour, size and string MUST come from the tokens and the ARB file (C7, C9).

## Key entities

- No new entity. All dates reads the cards Coming up shows ([data model](../../docs/architecture/data-model.md)).

## Success criteria

- **SC-001**: From Coming up, any date in the next 12 months is two taps away: the calendar button, then its row.
- **SC-002**: All dates with 200 cards opens and scrolls without a dropped frame on the reference phones (spec 015).

## Out of scope

- A calendar grid of days, a year of tiles, or filtering by circle (owner, 16 December 2026).
- Editing from All dates; the row leads to the card, which has Edit.
- Past dates.

## Decided with the owner

- **All dates replaces Jump to a month** (owner, 16 December 2026). The counter becomes a position marker only, and the month jump sheet (spec 011 story 2) retires, because All dates shows every month and leads to its cards.

## Decided at the owner's third review of 16 December 2026

On a phone the first build looked cramped next to the approved mockup (all-dates-grouped.png), so it now follows the mockup closely:

- Under the title, one line says how many dates the list holds: "22 dates in the next 12 months".
- Rows have the mockup's height: 12pt above and below, a 44pt face with a 2pt gap and a 3pt ring in the card's colour, the names in semibold and the line under them.
- A couple shows one face with both initials, as on their card, not two small overlapping faces that crowded the row.
- [NEEDS CLARIFICATION: the owner found the calendar symbol unclear ("looks like you can modify the date"). Asked on 16 December 2026 where All dates should live: a third view in the top switch (recommended), the words "All dates" in the bottom bar, or a clearer symbol. FR-001 changes with the answer.]

