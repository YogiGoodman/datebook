# 005. Coming up

**Status:** Built (iPhone checked 15 December 2026; Android check left) · **Milestone:** M3 · **Depends on:** 001 to 004

The home screen: every date in the next twelve months as a stack of cards, soonest first, moved through one card at a time. Its look and motion are fully specified in the UX decision log ([the card](../../docs/reference/ux-decision-log.md#the-card), [journey 2](../../docs/reference/ux-decision-log.md#journeys), D54 to D58, D63 to D66, D72 to D74); this spec turns them into acceptance criteria.

Settings, Add, Open, Circles and Import from Contacts are drawn here but their screens come in specs 006, 007, 009, 010 and 012. Until a control's spec lands, the control shows disabled and is announced as dimmed, and a card has no Open action; that spec enables it.

## User stories

### Story 1: See who's next (P1)

**Acceptance scenarios**

1. **Given** cards for Mum (10 January) and Sam (3 January), and today is 1 January, **when** Coming up opens, **then** Sam's card is in front and Mum's is next.
2. **Given** a card whose date is today, **when** Coming up opens, **then** it is in front, reads "Today" instead of a countdown, its date tile turns to the ink, and a birthday or anniversary keeps a 2pt border in its own accent colour all day, with no motion; "In memory" and Other keep only the tile (D127).
3. **Given** the app is open across local midnight, **when** the day changes, **then** the countdowns and the front card update without a restart ([date and time guide](../../docs/guides/date-and-time.md#when-the-day-changes-while-the-app-is-open)).
4. **Given** a shared anniversary, **when** its card shows, **then** it names "Sam & Leah" and reads "10 years".
5. **Given** an "In memory" card, **when** it shows, **then** it has no number and no celebratory words (D70).
6. **Given** Mum's birthday on Thursday 10 December, born 1966, and today is 7 December 2026, **when** her card shows, **then** it reads, top to bottom: "In 3 days" on the left of the header, the circle mark on the right, an "MJ" initials sphere, "Mum Jones", a date tile "DEC" over "10", "Turns 60" and "Birthday · Thursday" (see [Card words](#card-words)).
7. **Given** a birthday or anniversary today, **when** its card shows, **then** "Today" is a pill in the card's ink with a balloon (birthday) or a heart (anniversary) (D133), and three balloons in the card's hue (round, or hearts for an anniversary) rest in the top trailing corner; "In memory" and Other show none of these, and a short side-by-side card leaves out the balloons (D131).
8. **Given** that card is the front card for the first time that local day, **when** Coming up shows, **then** its balloons rise once from the bottom edge in 2.4s and stop, waiting while the app is in the background, another screen or sheet covers Coming up, or a screen over it is still leaving (such as the card shrinking back from its detail), so the rise plays whole; a touch puts them at rest; reopening the app that day shows them at rest; with Reduce Motion or Remove animations they are simply in place (D131).
9. **Given** a birthday or anniversary card on the day, **when** the resting balloons or the Today pill are tapped, **then** the balloons rise again and the card doesn't open; with Reduce Motion they cross-fade in over 150ms instead (D131, D23).

### Story 2: Move through the stack (P1)

**Acceptance scenarios**

1. **Given** the front card, **when** it is dragged past half a page or flung, **then** it settles on the left pile with `AppMotion.settle` and the next card comes to the front (D54).
2. **Given** a drag under half a page, **when** released, **then** the card returns with `AppMotion.returnToRest`.
3. **Given** the first or last card, **when** dragged further, **then** the stack bounces (iOS) or stretches (Android) and never wraps (D56).
4. **Given** any card, **when** the person taps either side of the page dots, or uses the screen reader's Next card or Previous card action, **then** the stack moves one card (D28, D57).
5. **Given** more than seven cards, **when** Coming up shows, **then** the dots are replaced by "3 of 48" (D72).
6. **Given** a drag, **when** it passes half a page, **then** one light haptic plays, the dots move, and the page background tints towards the new front card's colour over `AppMotion.tint` (D29, [card states](../../docs/reference/ux-decision-log.md#the-card)).
7. **Given** a card on the left pile, **when** its visible edge is tapped, **then** it comes back to the front (D57).
8. **Given** the front card, **when** a finger is held on it without moving, **then** it shows the pressed state (scale 0.98, fill 8% darker, D24); with keyboard, Switch Control or TalkBack focus it shows a 3pt ink ring 4pt outside the card.

### Story 3: The end, and back to today (P1)

**Acceptance scenarios**

1. **Given** the last card, **when** the person moves past it, **then** the closing card shows "That's everyone for the next 12 months", the number of dates, and Back to today (D63, D64).
2. **Given** the closing card or any card after the first, **when** Back to today is tapped, Coming up is tapped while selected, or the iOS status bar is tapped, **then** the riffle runs in under 0.45s, the first card lands with one soft haptic, and the riffle covers at most the last 8 cards (D65, D66, D76).
3. **Given** Reduce Motion, **when** going back to today, **then** a 150ms cross-fade replaces the riffle.
4. **Given** a riffle in progress, **when** the screen is touched, **then** the riffle stops and the first card is in front at once, with no haptic.

### Story 4: Empty, and first time (P1)

**Acceptance scenarios**

1. **Given** no cards, **when** Coming up shows, **then** one empty card, the welcome from spec 008, offers Start with an empty card and Import from Contacts (D48), and no dots show.
2. **Given** the first time two or more cards appear, **when** Coming up shows, **then** the front card nudges 28pt left and springs back once, and never again (D58). Reduce Motion skips it.

### Story 5: Opened from a reminder (P2)

**Acceptance scenarios**

1. **Given** the app is opened from `/coming-up?month=2027-01`, **when** Coming up shows, **then** January's first card is in front with no extra animation.
2. **Given** `/coming-up?card=<id>`, **when** Coming up shows, **then** that card is in front.
3. **Given** a month with no cards left, or a card id that no longer exists, **when** Coming up shows, **then** the first card on or after that month is in front, or the first card if there is none.

### Story 6: Fits every window (P2)

**Acceptance scenarios**

1. **Given** a compact window, **when** Coming up shows, **then** the card is the window width minus 28pt margins and fills the height between the segmented control and the bottom bar (D73).
2. **Given** a medium or expanded window, **when** Coming up shows, **then** the card is centred at most 430pt wide (D74).
3. **Given** 200% text, **when** a card shows, **then** the name wraps, the sphere shrinks and the card content scrolls; nothing is clipped but a name too long for the card (D87).
4. **Given** a window under 480pt tall (an Android phone in landscape), **when** a card shows, **then** the sphere and name sit on the left, the date on the right, and one card shows behind ([layout](../../docs/reference/ux-decision-log.md#layout)).
5. **Given** a 100-character name on a 320pt-wide window, **when** its card shows, **then** the name wraps only between words, the sphere shrinks to make room for more lines, the last line that fits ends in an ellipsis only if the name still doesn't fit, the date row stays on the card, and a screen reader reads the full name (D87).
6. **Given** a single word wider than the card, **when** its card shows, **then** it shrinks, to 75% of its size at most, and wraps inside itself only if it is still too wide (D87).

## Card words

| Occasion | Meaning line | Detail line |
|---|---|---|
| Birthday, year known | "Turns 60" | "Birthday · Thursday" |
| Birthday, no year | "Birthday" | "Thursday" |
| Anniversary, year known | "10 years" | "Anniversary · Thursday" |
| Anniversary, no year | "Anniversary" | "Thursday" |
| In memory | "In memory" | "Thursday" |
| Other | Its label, such as "Name day" | "Thursday" |

- The count follows the [ages and years rule](../../docs/guides/date-and-time.md#ages-and-years): shown only when the year is known and the count is at least 1.
- The countdown reads "Today", "Tomorrow" or "In 3 days" ([countdown](../../docs/guides/date-and-time.md#countdown)).
- The date tile is the short month in capitals over the day, from the device locale. The weekday is the occurrence's full weekday name.
- The initials are the first letters of a person's first and last words ("MJ", or "M" for one word). A shared card shows each person's first letter ("SL"). The card takes the first person's colour.
- The screen reader reads one sentence: "Mum Jones, Turns 60, Thursday 10 December, In 3 days, Family", with the date in the device's region.
- The empty card is the welcome (spec 008): "Keep the dates that matter", then "Add a birthday, an anniversary or a day to remember.", with Start with an empty card and Import from Contacts.
- The closing card's count reads "48 dates". On the closing card the last dot stays active and the counter reads "48 of 48".

## Edge cases

- One card: one dot, then the closing card. No first-run nudge (it needs two).
- 29 February in a non-leap year shows and sorts as 28 February (D71).
- A card added, edited or deleted while Coming up is open: the stack updates in place and keeps the same card in front; if that card was deleted, the card now at its position is in front.
- A person in three circles: the first circle's dot and name, then "+2".

## Requirements

- **FR-001**: The stack MUST be a `PageView` with a per-card transform that is a pure, unit-tested function of the page value ([v1 plan](../../docs/reference/v1-architecture-plan.md#stacks-navigation-and-hints)).
- **FR-002**: At rest only the card on the left pile, the front card and two behind it MUST be built; during a swipe at most one more on each side. The riffle draws at most 8 cards ([performance budget](../../docs/reference/ux-decision-log.md#performance-and-battery-budget)).
- **FR-003**: Each card MUST be one screen reader element read as one sentence, with Next card, Previous card and Open actions.
- **FR-004**: Cards MUST be ordered by next occurrence, then by names, and cover twelve months from today.
- **FR-005**: The bottom bar MUST hold Settings (leading), the dots or counter (centre) and Add (trailing); the top holds only the Coming up | Circles control (D47, D59).
- **FR-006**: The circle mark MUST show a dot and the circle's name, "+1" for a second circle (and "+N" for more), and nothing when there is none (D61).
- **FR-007**: The first-run hint flag MUST be stored in settings (`hint.pagingSeen`).
- **FR-008**: Depth MUST use solid colours mixed towards the page colour, never transparency, and cards MUST use no `Opacity` widget, blur or clipping layer (D55, [performance budget](../../docs/reference/ux-decision-log.md#performance-and-battery-budget)).
- **FR-009**: The riffle's gap between cards MUST shrink from 55ms when needed so the whole riffle takes at most 450ms (D65).
- **FR-010**: With Increase Contrast, secondary text MUST be full ink and the closing card's button a solid primary button (D75).
- **FR-011**: The day's mark MUST be the date tile in the ink and, for a birthday or anniversary, a steady border in the card's accent colour, at least 3:1 against its fill, drawn from tokens; nothing is added for a screen reader (D127).
- **FR-012**: A birthday or anniversary on the day MUST also show the Today pill and the balloons, drawn from tokens with no image assets and no clipping layer; the day's rise MUST play at most once per local day, only while the card can be seen, stored in settings (`celebration.lastDay`), and never with Reduce Motion, easing in on a spring with a sway that calms to still; a tap on the balloons or the Today pill MUST replay it (D131).

## Success criteria

- **SC-001**: The transform, ordering, card words and riffle timing have unit tests; every story scenario has a widget test.
- **SC-002**: `DateCard`, `EmptyCard`, `ClosingCard`, `PageDots` and `SegmentedSwitch` have golden tests in light, dark and 200% text.
- **SC-003**: Swiping through 48 cards holds 60fps in a profile build on the slowest test device, with Remove animations on and off.

## Out of scope

- Search and month jump (spec 011). Hold menu actions beyond Open (spec 006 and 007).
- Photos in the sphere (spec 007 adds the photo picker and shows them). Call and Message on the day (spec 006).
