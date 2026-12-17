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

1. **Given** a circle card, **when** tapped, **then** it shrinks into a lid and its people slide out beneath it as a stack of date cards, soonest first, as in All dates: one card, at first the last, shows whole with its date tile and the others their face, name, "Birthday · 9 Jun" and countdown (D39, D40, D43, D120).
2. **Given** the people stack, **when** a folded card is tapped, **then** it opens in place and the open one folds, as in All dates (D119, D120); **when** the open card is tapped, **then** it pulls out full size as the opened card (spec 006); its Close or swiping it down puts it back (D40; the owner chose the opened card on 16 December 2026, so a tap on its face, which holds Call and Message, does not). The opened card covers the screen as everywhere else, so no pile shows to tap; the owner chose Close and swipe down only on 16 December 2026.
3. **Given** inside a circle, **when** the person taps the lid, its Back button, swipes from the left edge (iOS) or uses Android back, **then** the people gather back into the circle card (D42).
4. **Given** any open, close or pull-out, **when** interrupted, **then** it reverses from where it is (D44).

### Story 3: Change who's in a circle (P1)

**Acceptance scenarios**

1. **Given** inside a circle, **when** Edit in the lid is tapped, **then** the people picker opens with current members ticked, plus New card (D51, D118).
2. **Given** a card's hold menu, **when** Add to circle is chosen and a circle picked, **then** the person joins it in three taps (D51).
3. **Given** a circle, **when** deleted and confirmed, **then** its people and cards remain (spec 003 story 4).

### Story 4: A new card from inside a circle (P2)

**Acceptance scenarios**

1. **Given** inside "Family", **when** + then New card is tapped, **then** the editor opens with Family filled in, and saving writes the person, date and membership together.

## Requirements

- **FR-001**: Circle cards MUST look unlike person cards: a folder of up to four faces in a 2 × 2 tile, a group icon and "Circle · N people", never one large sphere (D60).
- **FR-002**: Import MUST never create circles (D49).
- **FR-003**: The circles stack MUST reuse the Coming up stack's paging and accessibility (spec 005 FR-001, FR-003).
- **FR-004**: A deleted circle MUST show no message when the delete works, since the circle leaving is the result; a failed delete says so in a note (D123). The owner first chose "Circle deleted", then dropped it as noise on 17 December 2026.

## Decided at the review of 16 December 2026

The owner reviewed the built screens and approved all twelve recommendations on 16 December 2026, before more Import work.

- **The segmented control stands out (D105).** The selected segment was the page colour, which takes the card tint (D81), so it blended in. On iOS the thumb is white with a soft shadow in light mode and grey (#636366) in dark mode, as `UISegmentedControl` draws it; on Android, Material's segmented button colours.
- **A circle's colour can be chosen (D106).** New circle and Edit circle get a Colour row with the seven card colours; a new circle starts on the colour fewest circles have, as now.
- **A circle with no one in it (D107).** Its card shows an empty dashed folder, "No one in this circle yet" and **Add people**, which opens Edit circle.
- **Faces sized by how many (D107).** The 2 × 2 folder looked empty with one or two people. The folder now clusters the faces by count, as iMessage group photos do: one large face, two overlapping, three in a triangle, four in the grid. Under the name the circle card shows its next date ("Mum's birthday is in 12 days"). Amends FR-001 and D60: still never one sphere like a person card, because the cluster sits in the folder's tile with the group icon and "Circle · N people".
- **The end of the circles stack (D108).** Like Coming up's closing card, the last circle card is followed by one that says "That's all your circles" with **New circle** and **Back to the first**.
- **The circle mark opens the circle (D109).** On a person's card the mark is a small tinted capsule with the circle's dot and name, at least a 44pt target, and a tap opens that circle. A card in more circles keeps D61's "+1" inside the capsule, and a tap then asks which circle to open (an action sheet on iOS, a menu on Android). Amends D61.
- **Editing from inside a circle (D110).** A card in the pile has the same hold menu as on Coming up, with Edit, so editing takes two steps as it does on Coming up. Saving from that menu returns to the pile, where Back or the edge swipe goes home. Close, swipe down and Android back stay as they are. Amends story 2.2, which stays the tap's behaviour.

## Decided at the owner's second review of 16 December 2026

The owner asked for these on the evening of 16 December 2026.

- **Add to circle can take a card out (D112).** A ticked circle is no longer dimmed: tapping it takes the card's people out of that circle, as a ticked menu item toggles. Their cards stay. This amends the plan's "ticked and dimmed".
- **New circle from Add to circle asks only for a name (D112).** It opens an alert with one name field, as Photos asks for a new album's name, and creates the circle with the card's people and the colour fewest circles have. You stay on the card. The full New circle sheet stays for + and the intro.
- **The empty folder adds people (D113).** On a circle with no one in it, tapping the dashed folder with the person and plus opens Edit circle, as **Add people** does.
- **The closing card has no New circle (D114).** + already makes a circle, so a second way on the closing card was a repeat. It keeps "That's all your circles" and **Back to the first circle**. Amends D108.

## Decided at the owner's third review of 16 December 2026

- **The lid is Back, the name and Edit (D118).** Inside a circle the lid shows Back, the circle's name with "Circle · N people", and **Edit**, the word as on the opened card (D96), which opens Edit circle. The folder of faces and + go: + read as "add" but opened the circle's editor, and the faces repeated the pile just below. Amends story 3.1 and D101.
- **Add to circle stays open (D117).** Each tap ticks or unticks a circle at once and the list stays up for the next, until Done, as the editor's Circles menu does. New circle still closes it and asks for a name. Amends D112.

## Decided at the owner's fourth review of 17 December 2026

- **The people are a stack like All dates (D120).** Each card showed only a 76pt strip over the next, and the last was the whole opened card with its large face, which was hard to read. The circle now uses All dates' stack: compact cards with a readable line, one open, the next card tucked over its edge with no gap. A tap on a folded card opens it in place; a tap on the open card opens the opened card. The hold menu stays. Amends stories 2.1 and 2.2, D40 and D41.
- **The lid fits its content (D120).** Its 96pt height was kept for the folder of faces, which D118 removed, so it held empty space. It is now as tall as Back, the name and the count with the usual margin.
- **The stack opens its last card.** In circles and All dates a stack opens its last card first, which nothing covers, as Wallet shows its front pass whole. The owner chose the last card on 17 December 2026, after trying the soonest: opening the first card looked odd, as nothing in a stack shows it whole first. It amends the soonest, chosen earlier the same day.
