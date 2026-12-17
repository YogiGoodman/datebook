# 016. All dates

**Status:** Built; device check left · **Milestone:** M4 · **Depends on:** 005, 010, 011

The whole year at a glance: a toggle in Coming up's bottom bar shows every coming date in place of the cards, grouped by month, as people rather than cards. Coming up shows one date at a time; this shows them all, so the person can see a busy month coming, or check who's in March, without swiping through the stack. The owner asked for it on 16 December 2026 and chose this design the same day, after six rounds of mockups (D115).

## User stories

### Story 1: See the year (P1)

The person taps the All dates toggle and sees everyone's next date for the coming twelve months, a month at a time, with how far away each is.

**Why P1:** it is the feature.

**Independent test:** with cards in three months, tap the All dates toggle and check the months, rows and countdowns against the cards.

**Acceptance scenarios**

1. **Given** Coming up with cards, **when** the All dates toggle in the bottom bar is tapped, **then** Coming up shows every date by month in place of the cards, starting at the current month; the switch and the bar stay, the toggle shows the card-stack symbol, and the counter says how many dates there are (D121).
2. **Given** All dates, **when** it shows, **then** the dates are grouped by month for the next 12 months, soonest first, each month under a small heading such as "JANUARY 2027"; months with no dates are left out.
3. **Given** a month, **when** it shows, **then** its dates sit in one rounded group, one row each: the face with a thin gap and a ring in the card's colour, the name or the couple's names, one line such as "Turns 61 · 12 Jan · Tue" ("Birthday" when the year is unknown, "Anniversary", "In memory" or the label), and the countdown ("Tomorrow", "8 days") in a capsule in the card's colour.
4. **Given** today's date, **when** All dates shows, **then** its row says "Today".

### Story 2: Look at a date (P1)

Each month shows one card whole, at first its last, which nothing covers. The person taps another and it opens in place while the open one folds, as passes do in Wallet (D119).

**Why P1:** All dates is a quick look ahead, so a tap should show the whole card without leaving the month.

**Independent test:** in a month of three, tap the last card, check that it shows whole and the first card folded, then tap the middle one and check that the last folded.

**Acceptance scenarios**

1. **Given** All dates, **when** it opens, **then** each month shows one card whole, its last; the others show their top edge. The owner chose the last card on 17 December 2026, after trying the soonest: opening the first card looked odd, as nothing in a stack shows it whole first.
2. **Given** a month, **when** a folded card is tapped, **then** it opens in place to show whole, with its date tile, meaning and weekday, and the month's open card folds, both in one spring; no screen opens over the list. Tapping the open card does nothing. The next card sits over the open card's bottom edge, as everywhere in the stack, with no gap. Edit, Delete and the card's actions stay on Coming up (owner, 16 and 17 December 2026, replacing "the sheet closes and the stack moves to that card", then "it grows into the opened card over All dates", then "a second tap folds it back").
3. With Reduce Motion, the cards swap without the spring.
4. Other months keep their open card.
5. **Given** All dates, **when** the toggle is tapped again, **then** the cards come back with the stack where it was; **when** a search result is picked, **then** the cards come back with the stack at that card (D121).

## Edge cases

- No cards: the All dates toggle is hidden, as Search is, because the welcome card is the only thing to see.
- A person with two dates (a birthday and an "other" day) has two rows, each labelled, as on their cards (D70).
- A couple's card shows their card's face, both initials on one sphere, and both names (owner's third review).
- 29 February in a common year shows on 28 February, as everywhere (C4).
- Large text: from the first accessibility size the countdown moves under the name (owner's third review).
- A date today shows "Today" and sits first.

## Requirements

- **FR-001**: Coming up's bottom bar MUST have an All dates toggle between the counter and Search that switches Coming up in place between the cards and All dates: a calendar month grid (`CupertinoIcons.calendar`, SF Symbols' `calendar`) while the cards show, named "All dates", and a stack of cards (`CupertinoIcons.rectangle_stack`, SF Symbols' `rectangle.stack`, on both platforms) while All dates shows, named "Cards", each a plain button with no tint, as Files' view switch is; All dates fades in as each month's open card slides down into place, a month after the one above, and going back the stack fades in and slides down into place at the card that was in front, in the same spring (D122); each name is its tooltip and its spoken label (owner, 17 December 2026; [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars), [M3 icon buttons](https://m3.material.io/components/icon-buttons/guidelines), D121).
- **FR-002**: All dates MUST show the same dates as Coming up, in the same order, grouped by calendar month; no new table or query (C1).
- **FR-003**: Each month MUST show its name as a heading with its number of dates, over its cards as a stack, each overlapping the one before, one card whole, at first the last (owner's third review, amending the grouped list; [HIG Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables) for headings that separate groups, D40 for the stack).
- **FR-004**: Each card MUST be filled with its own colour and ink, as on Coming up (D04, D115).
- **FR-005**: Each row MUST read as one element: "Mum, turns 61, Tuesday 12 January, in 8 days", with a button trait; each month heading MUST be a header (WCAG 1.3.1).
- **FR-006**: Every colour, size and string MUST come from the tokens and the ARB file (C7, C9).

## Key entities

- No new entity. All dates reads the cards Coming up shows ([data model](../../docs/architecture/data-model.md)).

## Success criteria

- **SC-001**: From Coming up, any date in the next 12 months is two taps away: the All dates toggle, then its card.
- **SC-002**: All dates with 200 cards opens and scrolls without a dropped frame on the reference phones (spec 015).

## Out of scope

- A calendar grid of days, a year of tiles, or filtering by circle (owner, 16 December 2026).
- Editing from All dates; the row leads to the card, which has Edit.
- Past dates.

## Decided with the owner

- **All dates replaces Jump to a month** (owner, 16 December 2026). The counter becomes a position marker only, and the month jump sheet (spec 011 story 2) retires, because All dates shows every month and leads to its cards.

## Decided at the owner's third review of 16 December 2026

On a phone the grouped list looked plain, and the owner chose the stacks design instead (all-dates-stacks.png, 16 December 2026). It amends stories 1.2 and 1.3, FR-003 and FR-004:

- Each month has its name as a large heading ("January"; "January 2028" once the year turns) with how many dates it holds ("5 dates") on the right.
- Its cards lie in a stack in their own colours, each overlapping the one before, as the cards inside a circle do (D40). Every card shows its face, the names, what and when ("Turns 61 · 12 Jan") and the countdown ("In 8 days"). One card, at first the month's last, shows whole: its date tile, what it means and the weekday (D119).
- A couple shows one face with both initials, as on their card.
- At the first accessibility text size the countdown moves under the name and the line under it goes, so a card keeps to one face's height.
- **All dates is a view of Coming up, switched in place (D121).** The owner found the calendar symbol unclear ("looks like you can modify the date") and, on 17 December 2026, after mockups of a third view in the top switch, words in the bar and an in-place switch, chose a toggle in the bar with a calendar page with rows, paired with a card-stack symbol to go back. All dates is another view of the same dates, so it changes Coming up in place, as Files switches icons and list, rather than opening a sheet with ✕. Amends story 1.1, story 2.5 and FR-001. Later that day the owner swapped the rows for a month grid ("the rows one is not looking good") and asked for a card-stack symbol and a flip back to the card in front (D122). The tint went too: the symbol already names where a tap goes, so a highlight that said "on" was a second, competing signal. After trying the flip back, the owner found it too animated and asked for the subtler motion of a circle's people instead (D122). Later that day the owner asked for one page turning in on the way back, and only the first card moving on the way in, as in Wallet. After trying that on a device, the owner asked for at least two pages turning back to the card that was open, with no pretend pages, and for every month's first card to slide down in, top to bottom, subtler than a circle's people. After trying the two-page turn, the owner found it "not looking great" and asked for a subtle top-to-bottom slide of the card, or else a simple flip; the stack now slides down into place, the same move as All dates' cards, so both directions share one motion.

