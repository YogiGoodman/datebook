# 005. Coming up

**Status:** Draft · **Milestone:** M3 · **Depends on:** 001 to 004

The home screen: every date in the next twelve months as a stack of cards, soonest first, moved through one card at a time. Its look and motion are fully specified in the UX decision log ([the card](../../docs/reference/ux-decision-log.md#the-card), [journey 2](../../docs/reference/ux-decision-log.md#journeys), D54 to D58, D63 to D66, D72 to D74); this spec turns them into acceptance criteria.

## User stories

### Story 1: See who's next (P1)

**Acceptance scenarios**

1. **Given** cards for Mum (10 January) and Sam (3 January), and today is 1 January, **when** Coming up opens, **then** Sam's card is in front and Mum's is next.
2. **Given** a card whose date is today, **when** Coming up opens, **then** it is in front and reads "Today" instead of a countdown.
3. **Given** the app is open across local midnight, **when** the day changes, **then** the countdowns and the front card update without a restart ([date and time guide](../../docs/guides/date-and-time.md#when-the-day-changes-while-the-app-is-open)).
4. **Given** a shared anniversary, **when** its card shows, **then** it names "Sam & Leah" and reads "10 years".
5. **Given** an "In memory" card, **when** it shows, **then** it has no number and no celebratory words (D70).

### Story 2: Move through the stack (P1)

**Acceptance scenarios**

1. **Given** the front card, **when** it is dragged past half a page or flung, **then** it settles on the left pile with `AppMotion.settle` and the next card comes to the front (D54).
2. **Given** a drag under half a page, **when** released, **then** the card returns with `AppMotion.returnToRest`.
3. **Given** the first or last card, **when** dragged further, **then** the stack bounces (iOS) or stretches (Android) and never wraps (D56).
4. **Given** any card, **when** the person taps either side of the page dots, or uses the screen reader's Next card or Previous card action, **then** the stack moves one card (D28, D57).
5. **Given** more than seven cards, **when** Coming up shows, **then** the dots are replaced by "3 of 48" (D72).

### Story 3: The end, and back to today (P1)

**Acceptance scenarios**

1. **Given** the last card, **when** the person moves past it, **then** the closing card shows "That's everyone for the next 12 months", the number of dates, and Back to today (D63, D64).
2. **Given** the closing card or any card after the first, **when** Back to today is tapped, Coming up is tapped while selected, or the iOS status bar is tapped, **then** the riffle runs in under 0.45s, the first card lands with one soft haptic, and the riffle covers at most the last 8 cards (D65, D66, D76).
3. **Given** Reduce Motion, **when** going back to today, **then** a 150ms cross-fade replaces the riffle.

### Story 4: Empty, and first time (P1)

**Acceptance scenarios**

1. **Given** no cards, **when** Coming up shows, **then** one empty card offers Add a card and Import from Contacts (D48).
2. **Given** the first time two or more cards appear, **when** Coming up shows, **then** the front card nudges 28pt left and springs back once, and never again (D58). Reduce Motion skips it.

### Story 5: Opened from a reminder (P2)

**Acceptance scenarios**

1. **Given** the app is opened from `/coming-up?month=2027-01`, **when** Coming up shows, **then** January's first card is in front with no extra animation.
2. **Given** `/coming-up?card=<id>`, **when** Coming up shows, **then** that card is in front.

### Story 6: Fits every window (P2)

**Acceptance scenarios**

1. **Given** a compact window, **when** Coming up shows, **then** the card is the window width minus 28pt margins and fills the height between the segmented control and the bottom bar (D73).
2. **Given** a medium or expanded window, **when** Coming up shows, **then** the card is centred at most 430pt wide (D74).
3. **Given** 200% text, **when** a card shows, **then** the name wraps, the sphere shrinks and the card content scrolls; nothing is clipped.

## Requirements

- **FR-001**: The stack MUST be a `PageView` with a per-card transform that is a pure, unit-tested function of the page value ([v1 plan](../../docs/reference/v1-architecture-plan.md#stacks-navigation-and-hints)).
- **FR-002**: Only the front card and two behind it MUST be built ([performance budget](../../docs/reference/ux-decision-log.md#performance-and-battery-budget)).
- **FR-003**: Each card MUST be one screen reader element read as one sentence, with Next card, Previous card and Open actions.
- **FR-004**: Cards MUST be ordered by next occurrence, then by names, and cover twelve months from today.
- **FR-005**: The bottom bar MUST hold Settings (leading), the dots or counter (centre) and Add (trailing); the top holds only the Coming up | Circles control (D47, D59).
- **FR-006**: The circle mark MUST show a dot and the circle's name, "+1" for a second circle, and nothing when there is none (D61).
- **FR-007**: The first-run hint flag MUST be stored in settings (`hint.pagingSeen`).

## Out of scope

- Search and month jump (spec 011). Hold menu actions beyond Open (spec 006 and 007).
