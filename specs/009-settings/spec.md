# 009. Settings

**Status:** Built; device check left · **Milestone:** M3 · **Depends on:** 004, 007

The few things a person can change, and nothing more (C1): the monthly digest, its time, notification permission state, export and backup, and about. Reached from the leading button in the bottom bar (D47).

## User stories

### Story 1: The monthly digest (P1)

**Acceptance scenarios**

1. **Given** Settings, **when** shown, **then** a switch reads "Monthly digest" with the line "A week before each month with dates", and a time row shows the digest time in the locale's format (09:00 or 9:00 AM).
2. **Given** the switch turned off, **when** saved, **then** no digests are pending; nudges remain.
3. **Given** a new time picked with the platform time picker, **when** saved, **then** every reminder is rebooked at the new time.
4. **Given** notifications are denied in the system, **when** Settings shows, **then** it reads "Monthly digest is off" with a button that opens the system settings page, and no nagging anywhere else (D32).

### Story 2: Backup and export (P2)

**Acceptance scenarios**

1. **Given** Settings, **when** shown, **then** Export opens the export flow (spec 013), and one line explains that the phone's own backup already includes Datebook (D69).

### Story 3: About (P3)

**Acceptance scenarios**

1. **Given** About, **when** opened, **then** it shows the version, "Nothing leaves your phone", and the open-source licences page.

## Requirements

- **FR-001**: Settings MUST be one scrolling screen with platform grouping (inset grouped list on iOS, Material list on Android).
- **FR-002**: Settings MUST write through `SettingsRepository`, and rebooking MUST follow from the settings stream (spec 004 FR-011).
- **FR-003**: There MUST be no setting for theme, language, lead days or digest frequency (C1, C11).
