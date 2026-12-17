# 014. Home screen widgets

**Status:** Draft; moved to v1.1 (17 December 2026) · **Milestone:** v1.1 · **Depends on:** 003, 005

What's coming, on the home screen, without opening the app: the next few dates with a day-by-day countdown, so notifications can stay monthly (D78; [v1 plan](../../docs/reference/v1-architecture-plan.md#decisions-from-the-pre-build-review)).

## User stories

### Story 1: Next dates at a glance (P1)

**Acceptance scenarios**

1. **Given** a small widget, **when** shown, **then** it shows the next date: name, countdown ("In 3 days" or "Today") and the card's colour.
2. **Given** a medium widget, **when** shown, **then** it shows the next three dates.
3. **Given** the day changes, **when** the widget refreshes after local midnight, **then** countdowns are correct without opening the app.
4. **Given** a tap on a date, **when** the app opens, **then** that card is in front (`/coming-up?card=<id>`).

## Requirements

- **FR-001**: The app MUST write a JSON snapshot of the next 10 occasions (id, names, kind, month, day, count, color) to the shared app group (iOS) or app storage (Android) after every change; the database stays in the app's own container.
- **FR-002**: Widgets MUST compute countdowns from the snapshot and the device's current date, so they stay right for days without the app running.
- **FR-003**: iOS uses WidgetKit (SwiftUI); Android uses Jetpack Glance. Both follow the design tokens and support light, dark and large text.
- **FR-004**: The bridge package (for example `home_widget`) MUST get a decision entry.
