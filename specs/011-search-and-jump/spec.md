# 011. Search and jump

**Status:** Built; the device check is left · **Milestone:** M4 · **Depends on:** 005

Finding someone in a stack of a hundred cards without swiping through them all: pull down to search, tap the counter to jump to a month ([D72](../../docs/reference/ux-decision-log.md#decision-log), [v1 plan](../../docs/reference/v1-architecture-plan.md#decisions-from-the-pre-build-review)).

## User stories

### Story 1: Find a person (P1)

**Acceptance scenarios**

1. **Given** Coming up, **when** the person pulls down on the stack, **then** a search field appears with the keyboard up.
2. **Given** "pri" typed, **when** results show, **then** cards whose names contain "pri" (case and accent insensitive) are listed soonest first, and tapping one jumps the stack to it with `jumpToPage`.
3. **Given** no match, **when** results show, **then** one line says "No one called ‘pri’" with Add a card.

### Story 2: Jump to a month (P1)

**Retired by [016 All dates](../016-all-dates/spec.md)**: the owner chose on 16 December 2026 that All dates replaces it. All dates shows every month with its people and leads to their cards, so the counter is a position marker again.

**Acceptance scenarios**

1. **Given** the "3 of 48" counter, **when** tapped, **then** a month grid for the next 12 months opens, with months that have no dates dimmed, laid out from the locale's first day of the week where a calendar is shown.
2. **Given** a month, **when** tapped, **then** the stack jumps to its first card.

## Requirements

- **FR-001**: The name index MUST be in memory, built from the cards stream; no new table.
- **FR-002**: Matching MUST use locale-aware case folding and ignore diacritics.
- **FR-003**: Screen reader users MUST reach search through a labelled button as well as the pull gesture (WCAG 2.5.1).

## Decided at the review of 16 December 2026

The owner reviewed the built screens and approved all twelve recommendations on 16 December 2026, before more Import work.

- **No results (D104).** "No one called ‘…’" read oddly. With no match, search says **No results for "…"** with "Check the spelling or try a new search." under it, the wording of the system's own search empty state. **Add a card for "…"** below it is a tinted capsule like Edit on iOS (D97) and a tonal button on Android, so it reads as an action. It still carries the typed name into the editor. Amends story 1 and D102.
