# Roadmap

The order Datebook is built in. There are no dates: this is a personal project and moves at its own pace. Each milestone ends with something that runs, and each later milestone depends only on earlier ones.

**Progress: about 92% of v1** (17 December 2026). Specs 001 to 013, 016 and 017 are built, and the owner checked them on an iPhone and an Android phone on 17 December 2026. Spec 018, an anniversary's own photo, joined v1 on 17 December 2026 at the owner's choice and is built, with its device check left. Release readiness (015) is under way: the privacy manifest, export compliance, Android release signing, `docs/release.md` and the store listing text are in. What's left is the owner's: developer accounts, screenshots, a privacy policy and support URL, and the store submissions. Home screen widgets (014) move to v1.1: proposed on 17 December 2026, and the owner chose an order without them rather than "Widgets stay in v1".

Every v1 spec has its plan and tasks. 016 belongs to M4 next to 011; it was built before the rest of 012 because the owner asked for it. 014 keeps its stories, scenarios and requirements, and gets its `plan.md` and `tasks.md` when v1.1 starts.

| Milestone | Spec | What you can do when it's done | Status |
|---|---|---|---|
| **M1 Foundation** | [001 Project foundation](001-project-foundation/spec.md) | Clone, build and run an empty, themed, localised app; CI checks every push | Done |
| **M2 Core** | [002 Date engine](002-date-engine/spec.md) | Every date rule exists as tested pure Dart | Done |
| | [003 Local data](003-local-data/spec.md) | People, dates, couples, "In memory" days and circles are stored and migrate safely | Done |
| | [004 Reminders](004-reminders/spec.md) | A year of digests and nudges is booked and kept in step with the data | Done |
| **M3 Cards** | [005 Coming up](005-coming-up/spec.md) | Browse every date as a stack of cards | Done |
| | [006 Card detail](006-card-detail/spec.md) | Open a card: every date, notes, and its actions | Done |
| | [007 Card editor](007-card-editor/spec.md) | Add, edit and delete cards, including couples and "In memory" | Done |
| | [008 Welcome](008-welcome/spec.md) | A first launch that leads to the first card | Done |
| | [009 Settings](009-settings/spec.md) | Turn the digest on or off, pick its time, find export | Done |
| | [018 A photo for an anniversary](018-anniversary-photo/spec.md) | Give a couple's anniversary its own photo | Built; device check left |
| **M4 Finding and grouping** | [010 Circles](010-circles/spec.md) | Optionally group people | Done |
| | [011 Search and jump](011-search-and-jump/spec.md) | Find a person or jump to a month in a long stack | Done |
| | [016 All dates](016-all-dates/spec.md) | See every coming date for the year, grouped by month | Done |
| **M5 Data in and out** | [012 Import](012-import/spec.md) | Bring dates in from Contacts, Calendar and files; call or message on the day | Done |
| | [013 Export](013-export/spec.md) | Take dates out as Datebook, vCard, iCalendar or CSV | Done |
| **M6 Release** | [015 Release readiness](015-release-readiness/spec.md) | Ship to the App Store and Google Play | In progress; store steps left to the owner |
| | [017 App icon](017-app-icon/spec.md) | The teal planner icon on every platform, from one SVG source | Done |
| | [020 Animal faces for a card](020-animal-avatars/spec.md) | Give a birthday or anniversary a friendly animal face instead of a photo | Built; device check left. Ships in a closed-testing update (owner, 21 December 2026) |
| | [021 A card's kind at a glance](021-card-kind-icon/spec.md) | An icon by the countdown says whether a card is a birthday, anniversary, "In memory" or other day | Built; device check left |
| **v1.1** | [014 Home screen widgets](014-home-widgets/spec.md) | See what's coming without opening the app | Moved to v1.1 |

## What is deliberately not on the roadmap

Each of these was considered and left out of v1 (C1). Adding one needs a new spec.

- Accounts, sync or any server. Backup is the operating system's plus manual export ([D69](../docs/reference/ux-decision-log.md#decision-log)).
- Lunar and Hindu calendar dates ([date and time guide](../docs/guides/date-and-time.md#calendars)).
- Gift lists, budgets, sending messages or cards from the app.
- Linking a hand-made card to a contact for Call and Message ([019](019-link-a-contact/spec.md), dropped by the owner on 19 December 2026: it saves a tap or two, doesn't reach WhatsApp, and adds a row and a permission prompt).
- One-off or future-dated days (such as a due date). Every day repeats each year, and a year, when known, is in the past (owner's choice, 15 December 2026).
- More than one notification a month by default, badges or streaks (C11).
- Purchases. When added later: one non-consumable unlock with Restore ([v1 plan](../docs/reference/v1-architecture-plan.md#decisions-from-the-pre-build-review)).
- Languages other than English, though everything is ready for them (C9).
