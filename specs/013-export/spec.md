# 013. Export

**Status:** Planned · **Milestone:** M5 · **Depends on:** 003

Taking dates out, all or some, as a Datebook file, vCard, iCalendar or CSV, through the system share sheet ([journey 8](../../docs/reference/ux-decision-log.md#journeys), [data model](../../docs/architecture/data-model.md#the-datebook-file)).

## User stories

### Story 1: Back everything up (P1)

**Acceptance scenarios**

1. **Given** Settings, Export, **when** Datebook is chosen, **then** the card grid opens with everything ticked and Include photos off, and Export hands a `datebook-YYYY-MM-DD.datebook` file to the share sheet.
2. **Given** that file, **when** imported on another device, **then** every person, date, circle, colour and note, and each photo when Include photos was on, is restored with the same ids.

### Story 2: Share with other apps (P1)

**Acceptance scenarios**

1. **Given** vCard, **when** exported, **then** one vCard 4 per person carries their name, birthday and anniversary, with `--MMDD` for dates with no year.
2. **Given** iCalendar, **when** exported, **then** one yearly all-day event per date, with `BYMONTH=2;BYMONTHDAY=-1` for 29 February.
3. **Given** CSV, **when** exported, **then** one row per date with columns `name, kind, date, label, circles`, dates as `YYYY-MM-DD` or `--MM-DD`.

### Story 3: Pick what to export (P2)

**Acceptance scenarios**

1. **Given** the card grid, **when** a circle filter is chosen, **then** only that circle's cards are ticked; individual cards can be ticked and unticked with the selection haptic.

## Requirements

- **FR-001**: Writers MUST be pure functions from cards to bytes in `lib/domain/contract/`, each round-trip tested with the importers from spec 012.
- **FR-002**: `exportedAt` MUST be UTC with a `Z`; no other instant is written.
- **FR-003**: Photos MUST go only in `.datebook` files, and only when the person turns on Include photos in the export sheet, off at first; vCard, iCalendar and CSV never carry them (owner, 17 December 2026: photos are personal, so sending them is a choice the person makes each time).
