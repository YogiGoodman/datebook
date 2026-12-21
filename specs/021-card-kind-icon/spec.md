# 021. A card's kind at a glance

**Status:** Built; device check left · **Milestone:** v1, in an update during Android closed testing · **Depends on:** 005, 007, 016

People skimming Coming up or All dates can't tell a birthday from an anniversary or an "In memory" day without reading the footer, because two cards can share a colour and the header only says how far away the date is. This spec adds one small icon in the card's ink that names the kind: a balloon, a heart, a sprig or a sparkle. It goes where the eye already looks for "when", so nothing new competes for the corner the circle mark owns (D61). The owner asked for it on 21 December 2026 and chose the layout from mockups ([D133](../../docs/reference/ux-decision-log.md#decision-log)).

## User stories

### Story 1: Tell a card's kind on Coming up (P1)

Swiping through the stack, a person sees at the top left of each card an icon before the countdown that says what kind of date it is.

**Why P1:** the cards are where people spend their time, and it's where the owner's users found the kind hard to see.

**Independent test:** open Coming up with one card of each kind and check the icon before each countdown.

**Acceptance scenarios**

1. **Given** a birthday in 3 days, **when** its card shows, **then** a balloon in the card's ink comes before "In 3 days" in a pill that matches the circle mark's, and the top right shows only the circle mark, if any.
2. **Given** an anniversary, an "In memory" day and an Other day, **when** each card shows, **then** the icon is a heart, a sprig and a sparkle.
3. **Given** a birthday or anniversary today, **when** its card shows, **then** the Today pill carries the same balloon or heart (D131).
4. **Given** the card editor with a date set, **when** the kind changes, **then** the icon in the header's countdown changes with it.

### Story 2: Tell a card's kind in All dates (P1)

Scanning the year in All dates (and a circle's list), each row's countdown at the right sits in a soft capsule after the same icon.

**Why P1:** the rows are where people skim the most dates at once.

**Independent test:** open All dates with one row of each kind.

**Acceptance scenarios**

1. **Given** rows of each kind, **when** All dates shows, **then** each countdown sits in a capsule of the ink at 14% after its kind's icon, and every capsule in All dates (or in one circle's list) has the same width.
2. **Given** text at 200%, **when** the countdown drops under the name, **then** the capsule follows it and its text wraps instead of running off the row.

## Edge cases

- A screen reader hears nothing new: the icon is decorative and the spoken sentence already names the kind.
- Increase Contrast: the icon is already the full ink.
- The share picture is unchanged.

## Requirements

- **FR-001**: Every card MUST show its kind's icon in the card's ink, never a colour of its own (D133, WCAG 1.4.1).
- **FR-002**: On a card the icon MUST lead the countdown at the top left, in a pill like the circle mark's, with no word for the kind; the top right stays the circle's alone (D61, D133).
- **FR-003**: On the day, the Today pill MUST use the same icon (D131, D133).
- **FR-004**: In All dates and a circle's list, the countdown MUST sit in a capsule after the icon, every capsule in the list the same width (D133).
- **FR-005**: Every size and gap MUST come from `AppSizes` (C7).

## Success criteria

- **SC-001**: In each kind, light and dark, the icon reads at least 3:1 against the card (it is the ink, at least 9:1).
- **SC-002**: Nothing clips at 200% text.

## Out of scope

- Changing a card's colour by its kind; each person's colour stays their own.
- A filter or sort by kind.
