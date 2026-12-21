# 007. Card editor

**Status:** Built (iPhone checked 15 December 2026; Android check left) · **Milestone:** M3 · **Depends on:** 003, 005, 006

Adding and editing a card in four taps or fewer: a name and a date are all it needs ([journey 4](../../docs/reference/ux-decision-log.md#journeys), D30, D31, D50 to D53, D70). This spec also asks for notification permission at the right moment (D32, D35).

## User stories

### Story 1: Add a birthday (P1)

**Acceptance scenarios**

1. **Given** Coming up, **when** the person taps +, types "Mum", taps Add the date, picks 10 December and taps Save, **then** a birthday card for Mum is saved and slides into its place in the stack with the save haptic.
2. **Given** the editor with no name or no date, **when** shown, **then** Save is dimmed at 40% and announced as dimmed.
3. **Given** a new card, **when** the editor opens, **then** the kind is Birthday, the colour is picked for the person, the circle is No circle (its row shows only once a circle exists, D95) and the year is empty (D52).
4. **Given** the date picker, **when** shown, **then** it is the platform's own (iOS wheel, Material picker) and the year is optional (D30).
5. **Given** the name field, **when** the person types, **then** it takes up to 100 characters as people read them (so a name in any script counts fairly), and a counter shows only within the last 10 (D85).

### Story 2: Anniversaries for two, and "In memory" (P1)

**Acceptance scenarios**

1. **Given** kind Anniversary, **when** the editor shows, **then** it offers a "With" field where the second person's name is typed; it suggests no names (D129).
2. **Given** Sam and Leah on one anniversary, **when** saved, **then** one card "Sam & Leah" exists (D70).
3. **Given** kind "In memory", **when** chosen, **then** the preview shows no age or celebratory words and the day-before nudge defaults off.

### Story 3: Edit and delete (P1)

**Acceptance scenarios**

1. **Given** an existing card, **when** Edit is chosen and the date changed and saved, **then** the card moves to its new place and reminders are rebooked.
2. **Given** Delete in the editor, **when** confirmed, **then** the occasion is deleted and the person remains if they have other dates (spec 003 story 4).

### Story 4: Ask for notifications at the right moment (P1)

**Acceptance scenarios**

1. **Given** the first card ever is saved, **when** the editor closes, **then** one card explains "Get one quiet note a week before each month starts" with Turn on and Not now; Turn on shows the system prompt (D32, D35).
2. **Given** the system prompt, **when** the person allows notifications, **then** reminders are rebooked at once, because iOS keeps no booking made before permission ([platform limits](../../docs/guides/date-and-time.md#platform-limits-that-shape-the-design)).
3. **Given** the person chose Not now or declined, **when** later cards are saved, **then** the explanation never shows again (`notifications.explained`).
4. **Given** the explanation, **when** it shows, **then** it offers "Also remind me the day before each date" as a switch that starts on; whichever button closes it, keeping the switch on turns the nudge on for every card so far except "In memory" days, and new cards (and people imported from Contacts, Calendar or vCard) start with it on (`reminders.dayBeforeByDefault`); turned off, it turns off for the cards so far and new cards start with it off. Until the sheet is answered, new cards start with it on, so the first card and a phone that answered the sheet before this change both get it (D126). Swiping the sheet away keeps it on (C11, A34; the owner's choice on 17 December 2026).

### Story 5: Photo, notes, nudge and colour (P2)

**Acceptance scenarios**

1. **Given** the photo in the editor's header, **when** tapped, **then** the system photo picker opens; a chosen photo is resized to the sphere's display size at 3x and saved in the app's photos folder. On a birthday or anniversary, a sheet with Choose a photo and Choose an avatar comes first ([spec 020](../020-animal-avatars/spec.md), D132).
2. **Given** the day-before toggle, **when** turned on, **then** the person's `remindDayBefore` is saved and a nudge is booked.
3. **Given** the colour swatches, **when** one is tapped, **then** the card preview changes colour live.
4. **Given** a card for one person that has a photo, **when** the photo is tapped, **then** an action sheet offers Choose another photo, Remove photo (destructive) and Cancel; Remove photo shows the initials again, and the photo file is deleted only when the card is saved (D86). Without a photo, a tap opens the picker directly on "In memory" and Other cards; on a birthday or anniversary the sheet also offers Choose an avatar (spec 020, D132).

## Edge cases

- 29 February with a non-leap year is rejected at the picker with a message (spec 002).
- The keyboard never resizes the layout; the card moves by the keyboard's height (D31).
- Leaving with unsaved changes asks to discard them.

## Requirements

- **FR-001**: The editor MUST be a sheet at `/card/new` and `/card/:occasionId/edit`, with an optional `circleId` query that pre-fills the circle, and an optional `name` query that pre-fills the first name (spec 011, Add a card from search).
- **FR-002**: Save MUST call `CardRepository.saveCard` once, so person, date and membership are one transaction.
- **FR-003**: A new card's colour MUST be the palette colour least used so far, ties broken in palette order.
- **FR-004**: Every field MUST have a screen reader label and the sheet MUST pass the screen checklist.
- **FR-005**: A person's name MUST be at most 100 characters, counted as grapheme clusters (D85).
- **FR-006**: The editor's card MUST show the name by the card's name rule (D87): at least two lines, more as the photo shrinks to make room, an ellipsis on the last line only when it still doesn't fit; the name field always holds the whole name.
- **FR-007**: The occasion and circle MUST be chosen with the platform's control in grouped rows: a row whose value opens the system menu with a check on the current value, in grouped rows on both platforms: an inset grouped list on iOS, Material containers on Android (D89).
- **FR-008**: Delete and Discard MUST confirm with an action sheet on iOS and a dialog on Android (D90).
- **FR-009**: The editor MUST use the platform's form colours and three text levels (D92): on iOS an elevated sheet with grouped rows, a label above a value at the secondary level and hints at the placeholder level; on Android the same structure in Material's nearest neutral tones, the date a row like iOS's. No field has a full-strength stroke.
- **FR-010**: On iOS, text MUST use Apple's tracking for its size, except a style that sets its own (D93).
- **FR-011**: The editor's rows MUST follow D95: placeholders inside text fields on iOS, a leading icon on each non-text row, Remind me the day before in the date group, a centred red Delete with no icon, and a Circle row only once a circle exists.
- **FR-012**: The editor's bar MUST follow D96: on iOS Cancel is the ✕ symbol and Save the ✓ symbol in the prominent style, dimmed until the card can be saved; on Android a close icon and the word Save. Each keeps its spoken name.
- **FR-013**: The editor MUST follow D97: ✕ and ✓ on 44pt containers with 20pt semibold symbols on iOS, tonal and filled buttons on Android; an icon on every row of the first group, including text fields; 20pt row icons; rows at least 52pt tall on iOS; groups 24pt apart.
- **FR-014**: The editor MUST follow D99: on Android a date without a year is picked on a Month and a Day wheel, Material switches click as a selection, and the keyboard closes on a tap outside a field and when the form scrolls.

## Decided at the device check (15 December 2026)

- Names are capped at 100 characters (D85), and a photo can be removed (D86).
- **Anniversary photo: parked.** Photos belong to a person, and an anniversary is two people. A shared photo needs a photo on the occasion, which is a schema migration and a `.datebook` format change (C3), so it is left for a later spec rather than added at the end of this one. Future acceptance: *Given an anniversary, when its sphere is tapped, then a photo for the couple can be chosen.* Built in [spec 018](../018-anniversary-photo/spec.md).
- **Long names: one rule (D87).** A 100-character name broke words and pushed the date row off the Coming up card, and a name of one very long word shrank to unreadable text in the editor and detail. Names now shrink to 75% at most and wrap only between words; on the card, past two lines the sphere shrinks to make room, and an ellipsis on the last line that fits is the last resort, so the footer always stays. The detail shows the whole name. This amends the never-clip rule, approved by the owner on 15 December 2026. The first wording said "two lines at most", which the owner corrected the same day to match the approved rule: a name takes the room the sphere gives up.
- **Native choices and confirmations (D89, D90).** On an iPhone the occasion and circle dropdowns were Material's own, blending into the page with no clear place to tap, and Delete confirmed with an alert. The owner chose the native patterns: pop-up buttons in grouped rows on iOS, Material 3's exposed dropdown menu on Android, and an action sheet for Delete and Discard on iOS. The date wheels stay, as Contacts uses them for birthdays.
- **Form colours, text levels and tracking (D91, D92, D93).** On the iPhone the editor drew labels, values, hints and field lines all in one near-white on black, and its text looked loose next to Calendar. An evidence review against Apple's Calendar and Reminders and Material's colour roles found that the platforms use an elevated grey sheet, lighter groups and three text levels, and that Material's added letter spacing replaced Apple's tracking. The owner approved all of its recommendations: the platforms' form colours and text levels (D92), Apple's tracking on iOS (D93), and the seven dark card colours at one tone (D91). Secondary text at 85% in dark is left to the device check, to try only if it reads weak.
- **Android follows the iOS design (D89, D92).** The owner asked for Android to match the iOS design wherever Android has a native way to do it, without forcing it. Material 3 Expressive puts list rows in rounded containers, so the editor's grouped rows, value rows and text levels are the same on both; Android keeps its own date picker and confirmation dialog, which Material recommends and which have no iOS-style equivalent. Recorded in the platform strategy.
- **Rows like Reminders (D95).** On the iPhone the editor's floating labels sat apart from the row titles, Remind me the day before sat with the colour, and with no circles yet the Circle row opened a menu of one choice. The owner approved Reminders' pattern: placeholders in the fields, an icon on each row, the reminder beside the date, and Calendar's centred red Delete with no icon (the owner asked about a Delete icon; Apple's own apps use none). The Circle row waits for a first circle. The "?" boxes on iOS were the icon font missing from the app (A22).
- **Occasion emphasis: kept.** The bold line is the card's meaning, the most important fact: "Turns 61" or "8 years" when the year is known, the occasion's name only when it isn't; the occasion is always on the detail line below ([the card](../../docs/reference/ux-decision-log.md#the-card)). No icons: the words already say it, and an icon per occasion adds decoration the card's restraint avoids.

## Decided at the review of 16 December 2026

The owner reviewed the built screens and approved all twelve recommendations on 16 December 2026, before more Import work.

- **Circles for every card (D111).** The editor's circle row showed only for a new card. It shows for every card once a circle exists, as **Circles**, with its value "Family, Work" or "None", and opens the same tick list as Add to circle, because a person can be in several circles. A new card from inside a circle starts with that circle ticked. Saving writes the memberships with the card. Amends D95 and spec 010 story 4.
