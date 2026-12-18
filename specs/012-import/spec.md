# 012. Import

**Status:** Built; device check left · **Milestone:** M5 · **Depends on:** 003, 004, 006

Bringing dates in from the phone's Contacts and Calendar, and from Datebook, vCard, iCalendar and CSV files. Every source opens as a preview where cards can be picked or left out ([v1 plan](../../docs/reference/v1-architecture-plan.md#import-and-export), [journey 1](../../docs/reference/ux-decision-log.md#journeys), [date and time guide](../../docs/guides/date-and-time.md#import-and-export-formats)).

## User stories

### Story 1: Import from Contacts (P1)

**Acceptance scenarios**

1. **Given** Import from Contacts, **when** tapped, **then** the system Contacts permission prompt shows with the purpose string from spec 008, only now (D32).
2. **Given** permission, **when** the preview opens, **then** each contact birthday and anniversary is a mini card, all ticked, and likely duplicates (same name and same date as an existing card) unticked; the bar reads "24 of 26 selected" with Add 24 cards.
3. **Given** Add, **when** tapped, **then** the chosen cards are saved in one transaction, reminders are rebooked, and Coming up shows the soonest one with the save haptic.
4. **Given** a contact birthday with no year (Apple's 1604 placeholder or a `--MMDD` value), **when** imported, **then** the year is empty.
5. **Given** a contact with an anniversary and a linked partner who is also a contact, **when** imported, **then** one shared anniversary card is made; otherwise each contact gets their own card (the owner's choice on 17 December 2026).

### Story 2: Import a file (P1)

**Acceptance scenarios**

1. **Given** a `.datebook`, `.vcf`, `.ics` or `.csv` file opened from Files or shared to Datebook, **when** read, **then** the same preview opens.
2. **Given** a `.datebook` file with ids already present, **when** imported, **then** those cards are updated, not duplicated (data model).
3. **Given** a `.datebook` file with circles, **when** imported, **then** the circles are restored; other formats never create circles (D49).
4. **Given** a file with a newer major `formatVersion`, **when** opened, **then** a message names the app version needed and nothing is imported (C3).
5. **Given** an `.ics` yearly event on 29 February or with `BYMONTHDAY=-1` in February, **when** imported, **then** it becomes a 29 February date.

### Story 3: Import from Calendar (P2)

**Acceptance scenarios**

1. **Given** Import from Calendar and permission, **when** the preview opens, **then** it lists yearly recurring all-day events from the calendars the person picks, each as one card: a title such as "Mum's birthday" or "Sam & Leah's anniversary" becomes that birthday or anniversary, and any other title an "other" date named and labelled by it (the owner's choice on 16 December 2026).

### Story 4: Call or message on the day (P2)

Moved here from spec 006, because the phone number comes from the contact a card was imported from ([journey 6](../../docs/reference/ux-decision-log.md#journeys)).

**Acceptance scenarios**

1. **Given** today is the date and the person has a phone number from Contacts, **when** the card shows, **then** Call and Message buttons, 48pt tall, replace the footer detail.
2. **Given** Call, **when** tapped, **then** the system phone app opens with the number. Message opens the system composer.
3. **Given** no phone number, **when** the card shows on the day, **then** no buttons appear.
4. **Given** an "In memory" card on the day, **when** it shows, **then** no Call or Message buttons appear.

## Requirements

- **FR-001**: Every importer MUST map its source to domain models through the contract in `lib/domain/contract/` and MUST be a pure, unit-tested function from bytes to a preview list.
- **FR-002**: Fixtures MUST cover Apple Contacts, Google Contacts and Outlook vCards, Apple and Google Calendar `.ics` exports, and Excel, Numbers and Google Sheets CSVs.
- **FR-003**: Packages for Contacts, Calendar and file picking MUST each get a decision entry, and each MUST sit behind a service.
- **FR-004**: The Datebook file type MUST be registered (iOS UTType, Android intent filter) so `.datebook` files open in the app. On iOS it conforms to `public.zip-archive` as well as `public.data`, and it is shared as `application/zip`, because Gmail on iPhone refused it as an unknown type (the owner's report, 17 December 2026).
- **FR-005**: The phone number MUST come from the person's linked contact at the moment of use and never be stored (the owner's choice on 17 December 2026). The person needs a contact link, a new column with a migration (C3).
- **FR-006**: Saved cards MUST take the person to Coming up at the soonest imported card, with no note: the preview already said how many would be added (D123; the owner's choice on 18 December 2026, replacing the "12 cards added" note of 17 December).

## Decided at the review of 16 December 2026

The owner reviewed the built screens and approved all twelve recommendations on 16 December 2026, before more Import work.

- **Say what can be imported (D103).** The Import choice says which files Datebook reads, in its message: "Datebook reads contact cards (vCard), calendar files (.ics), spreadsheets (CSV) and Datebook backups." On iOS it is the action sheet's message; on Android a line above the choices. The choices run a file first, then Calendar, then Contacts last, so a Datebook backup, the one source that carries everything, leads (the owner's choice on 17 December 2026).
