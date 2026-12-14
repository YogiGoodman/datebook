# 012. Import

**Status:** Draft · **Milestone:** M5 · **Depends on:** 003, 004

Bringing dates in from the phone's Contacts and Calendar, and from Datebook, vCard, iCalendar and CSV files. Every source opens as a preview where cards can be picked or left out ([v1 plan](../../docs/reference/v1-architecture-plan.md#import-and-export), [journey 1](../../docs/reference/ux-decision-log.md#journeys), [date and time guide](../../docs/guides/date-and-time.md#import-and-export-formats)).

## User stories

### Story 1: Import from Contacts (P1)

**Acceptance scenarios**

1. **Given** Import from Contacts, **when** tapped, **then** the system Contacts permission prompt shows with the purpose string from spec 008, only now (D32).
2. **Given** permission, **when** the preview opens, **then** each contact birthday and anniversary is a mini card, all ticked, and likely duplicates (same name and same date as an existing card) unticked; the bar reads "24 of 26 selected" with Add 24 cards.
3. **Given** Add, **when** tapped, **then** the chosen cards are saved in one transaction, reminders are rebooked, and Coming up shows the soonest one with the save haptic.
4. **Given** a contact birthday with no year (Apple's 1604 placeholder or a `--MMDD` value), **when** imported, **then** the year is empty.
5. **Given** a contact with an anniversary and a linked partner who is also a contact, **when** imported, **then** one shared anniversary card is made [NEEDS CLARIFICATION: Contacts links partners inconsistently; otherwise make one card per contact?].

### Story 2: Import a file (P1)

**Acceptance scenarios**

1. **Given** a `.datebook`, `.vcf`, `.ics` or `.csv` file opened from Files or shared to Datebook, **when** read, **then** the same preview opens.
2. **Given** a `.datebook` file with ids already present, **when** imported, **then** those cards are updated, not duplicated (data model).
3. **Given** a `.datebook` file with circles, **when** imported, **then** the circles are restored; other formats never create circles (D49).
4. **Given** a file with a newer major `formatVersion`, **when** opened, **then** a message names the app version needed and nothing is imported (C3).
5. **Given** an `.ics` yearly event on 29 February or with `BYMONTHDAY=-1` in February, **when** imported, **then** it becomes a 29 February date.

### Story 3: Import from Calendar (P2)

**Acceptance scenarios**

1. **Given** Import from Calendar and permission, **when** the preview opens, **then** it lists yearly recurring all-day events from the calendars the person picks, each as an "other" date with the event title as its label.

## Requirements

- **FR-001**: Every importer MUST map its source to domain models through the contract in `lib/domain/contract/` and MUST be a pure, unit-tested function from bytes to a preview list.
- **FR-002**: Fixtures MUST cover Apple Contacts, Google Contacts and Outlook vCards, Apple and Google Calendar `.ics` exports, and Excel, Numbers and Google Sheets CSVs.
- **FR-003**: Packages for Contacts, Calendar and file picking MUST each get a decision entry, and each MUST sit behind a service.
- **FR-004**: The Datebook file type MUST be registered (iOS UTType, Android intent filter) so `.datebook` files open in the app.
