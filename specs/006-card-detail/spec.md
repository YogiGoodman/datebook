# 006. Card detail

**Status:** Built (iPhone checked 15 December 2026; Android check left) · **Milestone:** M3 · **Depends on:** 005

Opening a card shows everything about that date and that person: every date they have, their notes, and the same actions as the hold menu. See [journey 3](../../docs/reference/ux-decision-log.md#journeys) and D62. Call and Message on the day (journey 6) need a phone number from a linked contact, which only Import creates, so they are built in [spec 012](../012-import/spec.md) story 4.

## User stories

### Story 1: Open and close a card (P1)

**Acceptance scenarios**

1. **Given** a card in front, **when** it is tapped, **then** it expands into its detail with `AppMotion.expand`, showing the person's dates, notes and Edit.
2. **Given** the detail, **when** the person swipes down, taps Close or uses system back, **then** it shrinks back into the stack.
3. **Given** a person with a birthday and a name day, **when** either card is opened, **then** both dates are listed, the opened one first.
4. **Given** Reduce Motion, **when** a card opens or closes, **then** it cross-fades in 150ms.

### Story 2: Options on hold (P1)

**Acceptance scenarios**

1. **Given** a card, **when** it is long-pressed, **then** the platform context menu offers Edit, Add to circle, Share and Delete, Delete last and in red (D62).
2. **Given** the opened detail, **when** shown, **then** the same four actions are available in it.
3. **Given** Delete, **when** chosen, **then** a confirmation names what will be deleted ("Delete Mum's birthday?") and nothing is deleted without it (C3).
4. **Given** the hold menu has never been used, **when** the first card opened from Coming up closes, **then** a note says "Touch and hold a card to edit, share or delete it" once, and never again; using the hold menu first means it never shows (D128).
5. **Given** the hold menu open on Android, **when** the card or anything else outside the menu is tapped, **then** the menu closes, the card doesn't open and no focus ring is left on it (D62).

## Requirements

- **FR-001**: The detail MUST be reachable at `/card/:occasionId` so a payload or deep link can open it.
- **FR-002**: Share MUST hand a picture of the card to the system share sheet: a 4:5 PNG (1080 by 1350 pixels) with the card's colour edge to edge, the face in fading rings, the names and one line such as "Turns 61 · 10 January", and a small "Datebook" at the foot; no countdown, which would be wrong the next day, and no buttons. It is named after the person (`Mum.png`) and offered from the detail, the hold menu and a circle's cards (D124). Built first on 17 December 2026 as a one-card `.datebook` file; the owner then chose, the same day, "a shareable nicely styled image card" that is "polished, minimal and artistic", since a friend can't open a `.datebook` without the app and Gmail on iPhone refuses it. Moving dates between phones stays with Export (spec 013).
- **FR-003**: The header (photo, name and meaning), the dates and the notes MUST share the detail's only scrolling area, with platform scroll physics; the Close bar and the actions stay put. A swipe down with the scroll at its top closes the detail (story 1.2). (Journey 3 says notes alone scroll; the dates join them so 200% text never overflows, and the header joins them so a 100-character name shows in full (FR-005, D87), as a contact's name scrolls with its fields in Contacts. Decided by the owner on 15 December 2026.)
- **FR-004**: Edit, Add to circle and Share MUST show in the hold menu and the detail but stay disabled until specs 007, 010 and 013 build them, so the menu's layout is final now (as spec 005 did for Settings and Add). Spec 007 enabled Edit, spec 010 Add to circle, and Share followed spec 013.
- **FR-005**: The detail's title MUST show the whole name, with no line limit, wrapping only between words; a word wider than the line shrinks to 75% of its size at most and wraps inside itself only past that (D87).
- **FR-006**: The detail MUST show Close at the top left and Edit at the top right, with Add to circle, Share and Delete in the actions row at the bottom (D94). On iOS Close is the ✕ symbol and Edit the word (D96); both sit on a container (D97).
- **FR-007**: The detail's content MUST scroll under the status bar and Close and Edit, fading out at the top edge, as Wallet's passes (D99).
- **FR-008**: A deleted card MUST show no message when the delete works, wherever it started (the detail, the hold menu, the editor or a circle), since the card leaving is the result; a failed delete says so in a note (D123). The owner first chose "Card deleted", then dropped it as noise on 17 December 2026.

## Decided at the device check (15 December 2026)

- **Edit at the top right (D94).** Edit in the actions row at the bottom was hard to spot. Calendar and Contacts put Edit at the top right of an opened item, and Material puts an edit action in the top app bar, so Edit moves there and Close moves to the top left. The actions row keeps Add to circle, Share and Delete.

## Out of scope

- Call and Message on the day, and where the phone number comes from: [spec 012](../012-import/spec.md) story 4.
- Gift ideas (named in journey 3 but not in the data model; left out by C1 unless a spec adds them).
