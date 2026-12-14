# 006. Card detail

**Status:** Draft · **Milestone:** M3 · **Depends on:** 005

Opening a card shows everything about that date and that person: every date they have, notes, and on the day, quick ways to call or message. See [journeys 3 and 6](../../docs/reference/ux-decision-log.md#journeys) and D62.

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

### Story 3: On the day (P2)

**Acceptance scenarios**

1. **Given** today is the date and the person has a phone number from Contacts, **when** the card shows, **then** Call and Message buttons, 48pt tall, replace the footer detail.
2. **Given** Call, **when** tapped, **then** the system phone app opens with the number. Message opens the system composer.
3. **Given** no phone number, **when** the card shows on the day, **then** no buttons appear.
4. **Given** an "In memory" card on the day, **when** it shows, **then** no Call or Message buttons appear.

## Requirements

- **FR-001**: The detail MUST be reachable at `/card/:occasionId` so a payload or deep link can open it.
- **FR-002**: Share MUST hand a one-card `.datebook` file to the system share sheet (uses spec 013's writer).
- **FR-003**: Notes MUST be the only scrolling area, with platform scroll physics.
- **FR-004**: The phone number MUST come from the person's linked contact at the moment of use and never be stored [NEEDS CLARIFICATION: or stored on import from Contacts? Storing it adds a column and a privacy surface; reading live needs Contacts permission on the day].

## Out of scope

- Gift ideas (named in journey 3 but not in the data model; left out by C1 unless a spec adds them).
