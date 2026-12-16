# 010. Circles

**Status:** Built; the device check is left · **Milestone:** M4 · **Depends on:** 003, 005, 007

Optional groups of people (Family, School, Work), shown as a second stack beside Coming up. Nobody has to use them, and the rest of the app doesn't change for someone who never does (D39 to D45, D49 to D51, D60, D61; [journey 5](../../docs/reference/ux-decision-log.md#journeys)).

## User stories

### Story 1: Create the first circle (P1)

**Acceptance scenarios**

1. **Given** no circles, **when** Circles is selected in the segmented control, **then** the screen cross-fades to one intro card that says what circles are for, with New circle (D49).
2. **Given** New circle, **when** the person taps the suggested name "Family", ticks three people and taps Create, **then** the circle exists with those three, in four taps plus ticks (D50, D53).
3. **Given** the name field, **when** empty, **then** Create is dimmed.
4. **Given** at least one circle, **when** + is tapped on the Circles side, **then** a menu offers New card and New circle (D100).

### Story 2: Inside a circle (P1)

**Acceptance scenarios**

1. **Given** a circle card, **when** tapped, **then** it shrinks into a lid and its people slide out beneath it as one overlapping stack of upright cards, 76pt of each visible (D39 to D41, D43).
2. **Given** the people stack, **when** a card is tapped, **then** it pulls out full size as the opened card (spec 006); its Close, swiping it down or tapping the pile puts it back (D40; the owner chose the opened card on 16 December 2026, so a tap on its face, which holds Call and Message, does not). [NEEDS CLARIFICATION: the opened card covers the screen, as everywhere else, so no pile shows to tap; as built, Close and a swipe down put it back. Raised with the owner in the second code pull request.]
3. **Given** inside a circle, **when** the person taps the lid, its Back button, swipes from the left edge (iOS) or uses Android back, **then** the people gather back into the circle card (D42).
4. **Given** any open, close or pull-out, **when** interrupted, **then** it reverses from where it is (D44).

### Story 3: Change who's in a circle (P1)

**Acceptance scenarios**

1. **Given** inside a circle, **when** + in the lid is tapped, **then** the people picker opens with current members ticked, plus New card (D51).
2. **Given** a card's hold menu, **when** Add to circle is chosen and a circle picked, **then** the person joins it in three taps (D51).
3. **Given** a circle, **when** deleted and confirmed, **then** its people and cards remain (spec 003 story 4).

### Story 4: A new card from inside a circle (P2)

**Acceptance scenarios**

1. **Given** inside "Family", **when** + then New card is tapped, **then** the editor opens with Family filled in, and saving writes the person, date and membership together.

## Requirements

- **FR-001**: Circle cards MUST look unlike person cards: a folder of up to four faces in a 2 × 2 tile, a group icon and "Circle · N people", never one large sphere (D60).
- **FR-002**: Import MUST never create circles (D49).
- **FR-003**: The circles stack MUST reuse the Coming up stack's paging and accessibility (spec 005 FR-001, FR-003).
