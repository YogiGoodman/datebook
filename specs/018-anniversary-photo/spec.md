# 018. A photo for an anniversary

**Status:** Draft · **Milestone:** [NEEDS CLARIFICATION: v1 (M3, before the first release) or v1.1? Recommended: v1, see open questions] · **Depends on:** 003, 007, 012, 013

An anniversary is two people, and today its card can only show their initials, because a photo belongs to one person. This spec lets a couple's anniversary have its own photo, chosen and removed exactly as a person's photo is, so the card that marks a wedding or a first date can show the two of them together. Each partner's own photo stays on their own cards. It was parked in spec 007 ("Anniversary photo: parked") because it needs a schema migration and a `.datebook` change (C3); the owner asked for it on 17 December 2026.

## User stories

### Story 1: Choose a photo for a couple (P1)

Yogi adds Sam and Leah's anniversary. He taps the sphere at the top of the editor, picks a photo of the two of them, and the card shows it at once. Later he opens the card, taps the photo and chooses another, or removes it and the initials come back.

**Why P1:** it is the whole feature; without it the card has no way to show the couple.

**Independent test:** in the editor, make an anniversary, choose a photo, save, reopen: the photo is on the card and in the editor.

**Acceptance scenarios**

1. **Given** an anniversary in the editor with no photo, **when** the sphere is tapped, **then** the system photo picker opens; a chosen photo is resized to the sphere's display size at 3x, saved in the app's photos folder and shown on the editor's card at once (as spec 007 story 5.1).
2. **Given** an anniversary with a photo, **when** the sphere is tapped, **then** the same action sheet as a person's photo offers Choose another photo, Remove photo (destructive) and Cancel; Remove photo shows the initials again (D86).
3. **Given** a photo chosen, replaced or removed, **when** the editor is cancelled, **then** the card is as it was and any photo picked in this visit is deleted; **when** saved, **then** a replaced or removed photo's file is deleted (D86).
4. **Given** Sam has his own photo on his birthday card, **when** the anniversary gets a photo, **then** Sam's birthday card still shows his own photo, and the anniversary never shows Sam's photo in place of its own.

### Story 2: The couple's photo wherever the card shows (P1)

**Why P1:** a photo that only shows in the editor is no use.

**Independent test:** with an anniversary photo set, look at each place the card appears.

**Acceptance scenarios**

1. **Given** an anniversary with a photo, **when** it shows on Coming up, on a circle's stack, in the opened card, in search results, in the import preview or in the image Share sends (D124), **then** its sphere or face shows the couple's photo wherever a one-person card shows that person's photo.
2. **Given** an anniversary without a photo, **when** it shows anywhere, **then** it looks exactly as it does today.
3. **Given** a circle's face folder (D107), **when** Sam is in the circle, **then** it shows Sam's own photo, never the anniversary's: a circle's faces are people.

### Story 3: Kept in backups (P2)

**Why P2:** a backup that loses the couple's photo breaks C3's promise, but the photo can be chosen again, so it follows the P1 stories.

**Independent test:** export a `.datebook`, delete the app's data, import it: the anniversary has its photo.

**Acceptance scenarios**

1. **Given** an anniversary with a photo, **when** exported as Datebook, **then** the file carries the photo in `photos/` and names it in the occasion's `photo` field.
2. **Given** that file, **when** imported on an empty install, **then** the anniversary has the same photo; **when** re-imported over the same card, **then** the card's photo is updated, as a person's is.
3. **Given** a `.datebook` written before this spec, **when** imported, **then** every anniversary comes in without a photo and nothing else changes.

## Edge cases

- An anniversary changed to another kind in the editor: its photo is removed when the card is saved, as Remove photo does, and the first person's own photo shows again. Changed back before saving, the photo stays.
- A birthday changed to an anniversary: the person's photo is not copied to the couple; the sphere shows initials until a couple photo is chosen.
- The card is deleted: its photo file is deleted with it.
- One partner is deleted and the anniversary is left with one person: the anniversary keeps its photo.
- The photo file is missing (restored from a partial backup): the card shows the initials, as a missing person photo does.
- A `.datebook` names an occasion photo that isn't in the zip: the card comes in without a photo; the rest of the file imports.
- vCard, iCalendar and CSV exports don't carry occasion photos, as they carry no person photos today.

## Requirements

- **FR-001**: An anniversary MUST be able to hold one photo of its own, stored as a file name in the app's photos folder, never an absolute path (data model).
- **FR-002**: Choosing, replacing and removing it MUST work as a person's photo does: the same picker, size, action sheet and deletion on save (spec 007 story 5, D86).
- **FR-003**: Every place that shows a card's photo MUST show an anniversary's own photo; a person's photo MUST never stand in for it, and it MUST never stand in for a person's photo.
- **FR-004**: Adding the photo MUST be a schema migration with a test that upgrades a database at every earlier version and checks nothing was lost (C3, data model "Migrations").
- **FR-005**: The `.datebook` change MUST be additive: an optional `photo` on an occasion, in the same form as a person's (`photos/<id>.<ext>`). Readers MUST accept a file with or without it (C3, data model "The `.datebook` file").
- **FR-006**: The photo MUST be offered only for anniversaries; "In memory", Other and birthdays keep the person's photo as today.
- **FR-007**: No new strings, colours, sizes or durations: the feature reuses the photo button, its action sheet and its tokens (C7, C9).

## Key entities

- **Occasion**: gains an optional photo, used only by anniversaries. See [data model](../../docs/architecture/data-model.md); this spec adds `occasions.photo_path` (schema version 3) and an occasion's optional `photo` in `.datebook`.

## Success criteria

- **SC-001**: A couple's photo takes the same taps as a person's: the sphere, then the picker.
- **SC-002**: Databases at schema versions 1 and 2 upgrade with every row and field intact (migration test).
- **SC-003**: Export then import keeps the anniversary's photo byte for byte (round-trip test).

## Out of scope

- More than one photo per card, or a photo per partner on the anniversary card.
- Cropping or editing beyond what the system picker offers.
- Occasion photos for birthdays, "In memory" or Other days.
- Bumping `formatVersion`: an additive optional field doesn't need it (see open questions).

## Open questions

- [NEEDS CLARIFICATION: v1 or v1.1? Recommended: v1. v1 hasn't shipped, so the `.datebook` field joins the first released format instead of arriving as a change, and it is about one pull request of work while the store steps are with the owner. v1.1 would keep the release scope frozen.]
- `formatVersion` stays 1 (proposed, decision A35 when built): the field is optional and additive, older readers pass over unknown fields by contract, and a bump would make every older app refuse the whole file over one photo.
