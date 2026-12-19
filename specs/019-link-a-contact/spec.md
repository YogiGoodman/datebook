# 019. Link a contact

**Status:** Dropped (owner, 19 December 2026) · **Milestone:** none · **Depends on:** 007, 012

Call and Message on the day (spec 012 story 4) only show for people imported from Contacts, because the phone number comes from the contact a person was imported from. A card typed into the editor has no way to get one, so most people never see the buttons, although the website and the store description say you can "call or message the person straight from their card". This spec adds a Contact row to the editor, so any person on a card can be linked to a contact from the system picker. The number is still read from Contacts on the day and never stored (spec 012 FR-005). The owner chose this on 19 December 2026 over rewording the claim.

**Dropped.** On 19 December 2026, before any code landed, the owner decided the feature isn't worth it: it saves a tap or two on the day, it opens only Phone and Messages (most birthday wishes go by WhatsApp), and it adds an editor row and a Contacts prompt (C1). The website and store description no longer promise call or message. Call and Message for people imported from Contacts (spec 012 story 4) are unchanged. The spec stays for the record; its number isn't reused.

## User stories

### Story 1: Link a contact from the editor (P1)

Yogi typed in his sister's birthday by hand. He opens the card, taps Edit, taps **Contact**, picks "Asha Sharma" in the phone's own contact picker, and saves. On her birthday the card shows Call and Message.

**Why P1:** it is the whole feature; without it hand-made cards can't call or message.

**Independent test:** link a contact to a hand-made card whose date is today, with a number on that contact: Call and Message show on Coming up.

**Acceptance scenarios**

1. **Given** a birthday or Other day in the editor, **when** it shows, **then** a **Contact** row sits under the name, reading "None" when no contact is linked.
2. **Given** no contact linked, **when** Contact is tapped, **then** the system contact picker opens (no permission is needed to pick); a picked contact's name shows in the row at once, and Cancel leaves it as it was.
3. **Given** a contact linked, **when** Contact is tapped, **then** an action sheet on iOS (a bottom sheet on Android) offers Choose another contact, Unlink contact (destructive) and Cancel, as a photo's does (D86).
4. **Given** a link added, changed or removed, **when** the editor is cancelled, **then** the person's link is as it was; **when** saved, **then** the new link is kept with the person.
5. **Given** a person linked from the editor whose date is today and whose contact has a number, **when** Coming up shows their card, **then** Call and Message show exactly as for an imported person (spec 012 story 4).

### Story 2: Contacts access at the moment it's needed (P1)

**Why P1:** the picker needs no permission, but reading the number on the day does. Without access the link does nothing, silently.

**Independent test:** on a fresh install, link a contact; the system prompt shows once, right after the pick.

**Acceptance scenarios**

1. **Given** Contacts access not yet asked, **when** a contact is picked, **then** the system prompt shows then, with the purpose string from spec 008 (D32).
2. **Given** access declined, **when** a contact is picked or the editor opens on a linked person, **then** the link is still kept, and a line under the row says Call and Message need Contacts, with **Open Settings**.
3. **Given** iOS limited access that doesn't include the picked contact, **when** the editor shows, **then** the same line shows, since the number can't be read.

### Story 3: Both people on an anniversary (P2)

**Why P2:** a couple's anniversary already asks "Call Sam" or "Call Leah" when both have numbers (spec 012 story 4); hand-made couples should get the same.

**Acceptance scenarios**

1. **Given** an anniversary in the editor, **when** it shows, **then** there is one contact row per person, each named for its person ("Sam's contact", "Leah's contact").
2. **Given** both linked and today the date, **when** Call is tapped, **then** the existing chooser asks which person to call.

### Story 4: Fill in the name from the contact (P3)

**Acceptance scenarios**

1. **Given** a new card with an empty name, **when** a contact is picked, **then** the name field takes the contact's name. A name already typed is never changed.

## Edge cases

- An "In memory" card shows no contact row, as it shows no Call or Message (spec 012 story 4.4). Changing a card to "In memory" keeps any link on the person, unused.
- A linked contact later deleted from the phone: the row reads "Linked" in place of a name, and on the day there are no buttons, as for a contact with no number.
- A person imported from Contacts already has a link: the row shows it, and it can be changed or unlinked like any other.
- The same contact linked to two people: allowed; each reads its number on the day.
- Unlinking never touches the phone's Contacts.

## Requirements

- **FR-001**: The editor MUST offer a contact row for each person on a birthday, anniversary or Other card, and none on "In memory".
- **FR-002**: Picking MUST use the system contact picker through `ContactsService`, which needs no permission (A31, `FlutterContacts.native.showPicker`). No new package.
- **FR-003**: Only the contact's identifier MUST be stored, in the existing `people.contact_id` column; the number MUST still be read on the day and never stored (spec 012 FR-005). No schema change.
- **FR-004**: The contact's name shown in the row MUST be read from Contacts when the editor opens, never stored; without access or a match the row reads "Linked".
- **FR-005**: Contacts access MUST be asked right after the first pick when it hasn't been answered, never at editor open (D32, C2).
- **FR-006**: The link MUST stay out of `.datebook`, vCard, iCalendar and CSV exports, as today (spec 012 FR-005, data model).
- **FR-007**: New strings MUST live in `app_en.arb` with descriptions, follow the writing guide, and the row MUST have a spoken label that says what it does (C8, C9).

## Key entities

- **Person**: uses its existing optional `contactId` ([data model](../../docs/architecture/data-model.md)); the editor's `DraftPerson` gains it so a draft can change it.

## Success criteria

- **SC-001**: Linking takes two taps from the editor (Contact, then the contact).
- **SC-002**: A hand-made card linked to a contact with a number shows Call and Message on its day (device check).

## Out of scope

- Storing or typing a phone number by hand.
- Call and Message on days other than the day, or in the opened card.
- Filling in the date from the contact's birthday.
- Writing anything back to the phone's Contacts.

## Open questions

None. The owner picked this approach on 19 December 2026; the row's wording and placement follow D86 and the editor's existing rows.
