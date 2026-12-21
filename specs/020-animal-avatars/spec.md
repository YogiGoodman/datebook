# 020. Animal faces for a card

**Status:** Built; device check left · **Milestone:** v1, in an update during Android closed testing (owner, 21 December 2026) · **Depends on:** 007, 009, 018

Many people don't have a photo of everyone they keep a date for, and a card with only initials can feel bare. This spec adds a small set of ready-made animal faces, offered next to Choose a photo, so a birthday or anniversary card can have a friendly face in two taps without hunting through the photo library. The faces ship inside the app, so nothing is downloaded and nothing leaves the device (C2). They come from Microsoft's [Fluent Emoji](https://github.com/microsoft/fluentui-emoji) 3D set, which is published under the MIT licence; the licence is shown with the app's other open-source licences, and nothing in the app suggests Microsoft made or endorses Datebook. The owner asked for it on 19 December 2026.

## User stories

### Story 1: Give a card an animal face (P1)

Yogi adds his little brother but has no good photo of him. He taps the sphere at the top of the editor and chooses Choose an avatar. A sheet of animal faces opens; he taps the panda, the sheet closes and the card shows the panda at once. Later he opens the card, taps the panda and picks the koala instead, or removes it and the initials come back.

**Why P1:** it is the whole feature: a face for a card without a photo.

**Independent test:** in the editor, make a card, choose an animal, save, reopen: the animal is on the card and in the editor.

**Acceptance scenarios**

1. **Given** a birthday or anniversary in the editor with no photo, **when** the sphere is tapped, **then** an action sheet (a modal bottom sheet on Android) offers Choose a photo, Choose an avatar and Cancel (D132).
2. **Given** that sheet, **when** Choose a photo is tapped, **then** the system photo picker opens and works exactly as today (spec 007 story 5.1).
3. **Given** that sheet, **when** Choose an avatar is tapped, **then** a sheet opens with every animal face in a grid, each a circle the size of a target (D132); **when** a face is tapped, **then** the selection haptic plays (C11), the sheet closes and the editor's card shows that face at once.
4. **Given** a birthday or anniversary with a photo or an animal, **when** the sphere is tapped, **then** the sheet offers Choose another photo, Choose an avatar, Remove photo (destructive) and Cancel; Remove photo shows the initials again (D86, D132).
5. **Given** an animal chosen, replaced or removed, **when** the editor is cancelled, **then** the card is as it was and anything chosen in this visit is discarded; **when** saved, **then** a replaced or removed picture's file is deleted (D86).
6. **Given** an "In memory" or Other card, **when** the sphere is tapped, **then** it behaves exactly as today: the picker with no photo, D86's sheet with one, and Choose an avatar is never offered.
7. **Given** the animal sheet, **when** it is closed without a choice (✕, swipe down or the back gesture), **then** the card is unchanged.

### Story 2: An animal wherever the card shows (P1)

**Why P1:** a face that only shows in the editor is no use.

**Independent test:** with an animal on a card, look at each place the card appears.

**Acceptance scenarios**

1. **Given** a card with an animal, **when** it shows on Coming up, on a circle's stack, in the opened card, in search results, in a circle's face folder, in the import preview or in the image Share sends (D124), **then** it shows the animal wherever a card shows a photo, at the same size and crop.
2. **Given** an anniversary, **when** an animal is chosen, **then** it is the couple's own picture, as a photo is in spec 018; each partner's own picture stays on their own cards.

### Story 3: Credit where it's due (P1)

**Why P1:** the MIT licence requires its notice to ship with the faces, so the app can't ship them without it.

**Independent test:** open Settings, Open-source licences: Fluent Emoji is listed with Microsoft's MIT notice.

**Acceptance scenarios**

1. **Given** Settings, **when** Open-source licences is opened, **then** an entry named Fluent Emoji shows the full MIT notice, "Copyright (c) Microsoft Corporation", word for word as published.
2. **Given** any screen other than the licences page, the store listing or the store screenshots, **when** a person reads it, **then** neither Microsoft nor Fluent is named, and no Microsoft logo appears.

### Story 4: A face for two (P2)

Yogi opens Sam and Leah's anniversary. In the animal sheet the first face is a bear and a cat with a heart between them, made for a couple.

**Why P2:** an anniversary can already use any single animal; a pair is a nicer fit but not needed for the feature to work.

**Independent test:** open the animal sheet from an anniversary and from a birthday: the pair shows first on the anniversary and not at all on the birthday.

**Acceptance scenarios**

1. **Given** the animal sheet opened from an anniversary, **when** it shows, **then** the couple face comes first, followed by every single animal.
2. **Given** the animal sheet opened from any other kind of card, **when** it shows, **then** the couple face is not offered.

## Edge cases

- The same animal on several cards: each card gets its own copy of the picture, as if the same photo had been chosen twice, so removing it from one card leaves the others alone.
- A birthday with an animal changed to "In memory" or Other: the animal is now an ordinary photo, so it stays, as a photo would; the person can remove it there with Remove photo.
- A card's kind changes from anniversary to another kind with the couple face on it: the picture is removed on save, as spec 018 removes a couple photo.
- An animal on a card that is exported: it is a picture like any photo, so it travels in a `.datebook` file only when Include photos is on (spec 013 FR-003); vCard, iCalendar and CSV never carry it (see Decided).
- A `.datebook` file with an animal imported on another device: the card shows the animal, because the file carries the picture itself, not a reference to the app's set.
- A later version drops or redraws an animal: cards that already chose it keep the picture they have.
- Text at 200% (C8): the grid keeps each face at its size and shows fewer per row; the sheet scrolls.
- Dark mode: the faces keep their own light backgrounds, which read as a picture on the card in both modes, as a photo does.
- Screen readers: each face is a button with the animal's name ("Panda"; "Bear and cat" for the couple), and the sheet's title is read first.

## Requirements

- **FR-001**: The app MUST bundle about 20 animal faces as assets: the single animals in [The set](#the-set) and one couple face for anniversaries. Nothing is downloaded at run time (C2).
- **FR-002**: Every face MUST be friendly at a glance: looking forward, smiling or calm, with no bared teeth, frown or narrowed eyes. The fox, wolf, dragon and gorilla are left out for this reason (owner, 19 December 2026, on the fox).
- **FR-003**: Choosing an animal MUST save it as the card's picture in the same way as a chosen photo: copied into the app's photos folder as a JPEG at the sphere's display size at 3x, its file name stored in the existing `photo_path` (spec 007 story 5.1, spec 018 FR-001). There MUST be no schema change and no `.datebook` change (C1, C3).
- **FR-004**: The editor's photo sheet MUST follow D132: Choose an avatar joins D86's choices on both platforms, and the photo picker stays one tap from it.
- **FR-005**: The animal sheet MUST be a platform sheet with ✕ and a title, faces in a grid of circles at least the target size (C8), in the fixed order of [The set](#the-set), with the couple face first on an anniversary only.
- **FR-006**: Each face MUST have its name in `lib/l10n/app_en.arb` as its screen-reader label (C9); new strings follow the [writing guide](../../docs/standards/writing.md).
- **FR-007**: All face assets together MUST add less than 1 MB to the app, measured as the size of the bundled asset files. Grid thumbnails MUST be decoded at their shown size, not at full size.
- **FR-008**: The assets MUST be reproducible: a script in `tool/` builds them from the unmodified Fluent Emoji 3D PNGs (crop, pastel background, couple layout, resize, encode), and the source images' names and the upstream commit are recorded beside it.
- **FR-009**: The Fluent Emoji MIT notice MUST be registered with Flutter's licence registry so it shows in the existing Open-source licences page (spec 009), under the name Fluent Emoji. The notice MUST also be kept beside the assets in the repository.
- **FR-010**: The app, its strings, its store listing and its screenshots MUST NOT name Microsoft or Fluent outside the licences page, and MUST NOT use Microsoft logos or suggest Microsoft made, sponsors or endorses Datebook ([A36](../../docs/architecture/decisions.md)).
- **FR-011**: Choose a photo, its picker and its size MUST work exactly as before; only the sheet in front of them changes.
- **FR-012**: Animals MUST be offered only on birthdays and anniversaries. "In memory" and Other cards keep today's photo flow unchanged (owner, 19 December 2026).

## The set

Single animals, in the order they show. The first twelve were prepared for the store screenshots; the last eight come from the same Fluent Emoji 3D set. The owner asked to go ahead with 20 on 21 December 2026. Two of the eight first proposed, Unicorn and Turtle, face sideways in Fluent's art and so fail FR-002; Raccoon and Octopus, both front-facing, take their places.

| # | Face | Source |
|---|---|---|
| 1 | Bear | Prepared |
| 2 | Bunny | Prepared |
| 3 | Cat | Prepared |
| 4 | Puppy | Prepared |
| 5 | Panda | Prepared |
| 6 | Koala | Prepared |
| 7 | Lion | Prepared |
| 8 | Monkey | Prepared |
| 9 | Hamster | Prepared |
| 10 | Frog | Prepared |
| 11 | Owl | Prepared |
| 12 | Penguin | Prepared |
| 13 | Pig | Added |
| 14 | Mouse | Added |
| 15 | Tiger | Added |
| 16 | Raccoon | Added |
| 17 | Cow | Added |
| 18 | Chick | Added |
| 19 | Polar bear | Added |
| 20 | Octopus | Added |

Couple face, for anniversaries only: Bear and cat with a heart (prepared).

## Key entities

- **Animal face**: a bundled image with a stable id (such as `panda`) and a localised name. It is not stored on a card; once chosen it becomes an ordinary photo file. See [data model](../../docs/architecture/data-model.md), which this spec doesn't change.

## Success criteria

- **SC-001**: A card gets an animal face in three taps from the editor: the sphere, Choose an avatar, the face.
- **SC-002**: The bundled faces add under 1 MB to the app (a test sums the asset files). The 21 faces as JPEG at 588 px come to about 280 KB.
- **SC-003**: The licences page shows the Fluent Emoji notice word for word (widget test).
- **SC-004**: Every face passes the screen checklist: a spoken name, a target of at least the minimum size, and recognisable at the search result sphere's size.

## Out of scope

- Animals of the person's own design, colours, accessories or editing a face.
- Other emoji, illustrated people or Memoji-style avatars.
- Remembering which animal a card uses, or showing the chosen one as selected in the grid (the picture becomes a photo; see Decided).
- Downloading more faces later.
- Choosing an animal anywhere other than the card editor (for example during import).

## Open questions

None.

## Decided

- **Copied in as a photo** (owner, 19 December 2026): a chosen animal becomes an ordinary photo file (FR-003), with no schema or `.datebook` change. An animal therefore travels in an export only when Include photos is on, and the grid doesn't show which animal a card uses.

- **In v1, as an update during Android closed testing** (owner, 21 December 2026). This replaces the owner's choice of v1.1 on 19 December 2026: Google Play asks for two or three updates during closed testing, and this is one.
- **"Choose an avatar", not "Choose an animal"** (owner, 21 December 2026): the sheet's choice and title, and the sphere's spoken name "Choose a photo or avatar". Each face keeps its animal's name.
- **Birthdays and anniversaries only** (owner, 19 December 2026): "In memory" and Other cards don't offer animals (FR-012).

## Decisions this spec adds

These are recorded when the spec is accepted, in the same change.

- **D132** (UX decision log): the photo sheet with Choose a photo, Choose an avatar and Cancel when there is no picture, and Choose another photo, Choose an avatar, Remove photo and Cancel when there is one; the animal grid sheet. Sources: [HIG Action sheets](https://developer.apple.com/design/human-interface-guidelines/action-sheets), [M3 bottom sheets](https://m3.material.io/components/bottom-sheets/guidelines), the Contacts photo editor (which offers Memoji and emoji next to Photos), D86.
- **A36** (architecture decisions): bundling third-party images under the MIT licence: Fluent Emoji 3D, its notice in the licence registry and the repository, and no use of Microsoft's name or marks beyond that notice.
