# Roadmap

The order Datebook is built in. There are no dates: this is a personal project and moves at its own pace. Each milestone ends with something that runs, and each later milestone depends only on earlier ones.

**Progress: about 85% of v1** (17 December 2026). Specs 001 to 003 are done. Specs 004 to 011 and 016 are built and passed the device check on an iPhone (the owner checked 008 to 011 and 016 on 17 December, with no blockers); the Android phone check is left. 013 Export is built. 012 Import is built: files, Contacts, Calendar, and Call and Message on the day. Release readiness (015) is next. The owner chose to finish Import before release readiness (015) on 17 December 2026.

Specs 001 to 011 are complete with plans and tasks, 012 and 013 are planned, and 016 is built. 016 belongs to M4 next to 011; it was built before the rest of 012 because the owner asked for it. Later specs have their stories, acceptance scenarios and requirements written now, so the whole product is described; each gets its `plan.md` and `tasks.md` when work on it starts, against the code as it is then.

| Milestone | Spec | What you can do when it's done | Status |
|---|---|---|---|
| **M1 Foundation** | [001 Project foundation](001-project-foundation/spec.md) | Clone, build and run an empty, themed, localised app; CI checks every push | Done |
| **M2 Core** | [002 Date engine](002-date-engine/spec.md) | Every date rule exists as tested pure Dart | Done |
| | [003 Local data](003-local-data/spec.md) | People, dates, couples, "In memory" days and circles are stored and migrate safely | Done |
| | [004 Reminders](004-reminders/spec.md) | A year of digests and nudges is booked and kept in step with the data | Built; iPhone checked, Android check left |
| **M3 Cards** | [005 Coming up](005-coming-up/spec.md) | Browse every date as a stack of cards | Built; iPhone checked, Android check left |
| | [006 Card detail](006-card-detail/spec.md) | Open a card: every date, notes, and its actions | Built; iPhone checked, Android check left |
| | [007 Card editor](007-card-editor/spec.md) | Add, edit and delete cards, including couples and "In memory" | Built; iPhone checked, Android check left |
| | [008 Welcome](008-welcome/spec.md) | A first launch that leads to the first card | Built; iPhone checked, Android check left |
| | [009 Settings](009-settings/spec.md) | Turn the digest on or off, pick its time, find export | Built; iPhone checked, Android check left |
| **M4 Finding and grouping** | [010 Circles](010-circles/spec.md) | Optionally group people | Built; iPhone checked, Android check left |
| | [011 Search and jump](011-search-and-jump/spec.md) | Find a person or jump to a month in a long stack | Built; iPhone checked, Android check left |
| | [016 All dates](016-all-dates/spec.md) | See every coming date for the year, grouped by month | Built; iPhone checked, Android check left |
| **M5 Data in and out** | [012 Import](012-import/spec.md) | Bring dates in from Contacts, Calendar and files; call or message on the day | Built; device check left |
| | [013 Export](013-export/spec.md) | Take dates out as Datebook, vCard, iCalendar or CSV | Built; device check left |
| **M6 Release** | [014 Home screen widgets](014-home-widgets/spec.md) | See what's coming without opening the app | Draft |
| | [015 Release readiness](015-release-readiness/spec.md) | Ship to the App Store and Google Play | Planned; in progress |
| | [017 App icon](017-app-icon/spec.md) | The teal planner icon on every platform, from one SVG source | Built; iPhone checked, Android check left |

## What is deliberately not on the roadmap

Each of these was considered and left out of v1 (C1). Adding one needs a new spec.

- Accounts, sync or any server. Backup is the operating system's plus manual export ([D69](../docs/reference/ux-decision-log.md#decision-log)).
- Lunar and Hindu calendar dates ([date and time guide](../docs/guides/date-and-time.md#calendars)).
- Gift lists, budgets, sending messages or cards from the app.
- One-off or future-dated days (such as a due date). Every day repeats each year, and a year, when known, is in the past (owner's choice, 15 December 2026).
- More than one notification a month by default, badges or streaks (C11).
- Purchases. When added later: one non-consumable unlock with Restore ([v1 plan](../docs/reference/v1-architecture-plan.md#decisions-from-the-pre-build-review)).
- Languages other than English, though everything is ready for them (C9).
