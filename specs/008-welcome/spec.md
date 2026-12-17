# 008. Welcome

**Status:** Built; device check left · **Milestone:** M3 · **Depends on:** 005, 007; uses 012 when it lands

The first launch: one welcome card that leads to the first card, by import or by hand, with no account, tour or permission prompt at launch ([journey 1](../../docs/reference/ux-decision-log.md#journeys), D32, D36, D48).

## User stories

### Story 1: Start by hand (P1)

**Acceptance scenarios**

1. **Given** a fresh install, **when** the app opens, **then** a plain launch screen matching the first screen's background gives way to one welcome card: "Keep the dates that matter", with Start with an empty card and Import, which opens the same choice of sources as Settings, Import: a file, Calendar or Contacts (the owner's choice on 17 December 2026; spec 012).
2. **Given** the welcome card, **when** Start with an empty card is tapped, **then** the card editor opens (spec 007).
3. **Given** a fresh install, **when** the app opens, **then** no permission prompt appears.

### Story 2: Start from an import (P2, needs spec 012)

**Acceptance scenarios**

1. **Given** the welcome card, **when** Import and then Import from Contacts are tapped, **then** the Contacts prompt shows with the purpose string "Datebook reads birthdays and anniversaries to make cards. Nothing leaves your phone." and the import preview follows if allowed.
2. **Given** Contacts is declined, **when** the welcome card returns, **then** it is unchanged, with Start with an empty card and Import, because a file and Calendar still work; Import from Contacts then says where to turn Contacts on (spec 012).

## Requirements

- **FR-001**: The welcome card MUST show whenever there are no cards, not only on first launch (it is Coming up's empty state from spec 005).
- **FR-002**: Nothing about the welcome MUST be stored as "seen"; it depends only on the card count (v1 plan: counts, not flags).

## Decided at the device check (17 December 2026)

- **Import, not Import from Contacts.** The owner asked for the welcome card to say Import and open the choice Settings shows, so a Datebook file, the preferred source, is one tap away from an empty app. The declined-Contacts variant of the card (Add your first card, and a line about Settings) goes, since Import still offers a file and Calendar, and Import from Contacts explains itself when it is off. Amends stories 1.1, 2.1 and 2.2.
