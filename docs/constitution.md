# Datebook constitution

Version 1.2 · ratified 14 December 2026 · amended 17 December 2026

These are the rules every change to Datebook follows, whoever or whatever writes it. They are short on purpose. Each one is cited by number (for example **C4**) in specs, plans, reviews and commit messages. Where any other document disagrees with this one, this one wins.

## What Datebook is

Datebook keeps the birthdays, anniversaries and remembrance days of the people you care about. It shows them as a stack of cards. It sends one quiet note a week before each month that has dates in it. Everything stays on the device.

## The articles

### C1. Less is better

Build only what a spec asks for. No speculative abstractions, no "might need it later" options, no feature without a user story. Every new package needs an entry in [the decision record](architecture/decisions.md) that says why the platform or an existing package can't do the job. Deleting code is a feature.

### C2. Private by design

The app makes no network calls. There is no account, no server, no analytics and no crash SDK. Data leaves the device only when the person exports it or the operating system backs it up. Permissions are asked at the moment of use, never at launch.

### C3. Never break the person's data

This is Datebook's version of the Linux rule ["we do not break userspace"](https://lkml.iu.edu/hypermail/linux/kernel/0512.3/0985.html). Someone's list of birthdays is years of care, and losing it is the worst bug the app can have.

- Every database schema change ships with a step migration and a test that upgrades from every earlier schema.
- The Datebook file format changes by adding fields only. Readers keep unknown fields and accept every earlier `formatVersion`.
- No code path deletes a person or a date without an explicit action by the person.

### C4. Dates are calendar dates

A birthday is a day on the calendar, not an instant in time. All date and time code follows the [date and time guide](guides/date-and-time.md): occasions are stored as optional year, month and day; "now" comes from an injected clock; nothing does `Duration` arithmetic on calendar days. Every date rule is covered by tests across leap years, daylight saving changes and time zones.

### C5. Layers point one way

UI calls the domain and repositories, repositories call services, and the pure domain imports nothing from Flutter, plugins or the data layer. See [the architecture overview](architecture/overview.md). An architecture test fails the build when an import crosses a layer the wrong way.

### C6. Specs before code

Work follows spec, then plan, then tasks, then code ([how specs work](../specs/README.md)). The spec is the source of truth. A pull request that changes behaviour updates its spec in the same pull request. Code that disagrees with its spec is a bug in one of them, and the review decides which.

### C7. Every value is a token, and every token is logged

No colour, size, duration, curve or string is written inline in a widget. Values come from the [design system](design/design-system.md), and each token traces to a decision (D01, D02 ...) in the [UX decision log](reference/ux-decision-log.md) with its source.

### C8. Accessible by default

WCAG 2.2 level AA for contrast and targets; text scaling to 200% without clipping; screen reader labels and actions for everything; Reduce Motion respected; a non-swipe alternative for every swipe. See [UX guidelines](design/ux-guidelines.md). An inaccessible screen is unfinished, not "done with a follow-up".

### C9. Ready for every language from day one

v1 ships in English. Every user-facing string lives in an ARB file, plural and gender rules use ICU messages, and every date, number and list is formatted for the device locale. No string is built by gluing translated fragments together.

### C10. Responsive by window, not by device

Layout comes from the window the app has (size classes and safe areas), never from "is this a tablet". The same code serves phones, tablets, foldables and the Mac running the iPad app.

### C11. Quiet by default

At most one digest a month, only for months with dates, plus a day-before nudge per person. The nudge is offered once, when notifications are first explained, switched on there unless the person turns it off, and can be changed on every card. Missing a birthday is a worse failure than one extra note ([A34](architecture/decisions.md)). Haptics play at three moments only (threshold, save, selection). No badges, no streaks, no prompts to come back.

### C12. Tested, and checked on every push

Continuous integration runs formatting, strict analysis with zero warnings, and every test on every push and pull request. The pure domain has full test coverage of its rules. A bug fix starts with a failing test that reproduces it.

### C13. Small, reviewed, bisectable changes

One logical change per pull request, and each pull request lands on `main` as one squashed commit, so `main` is a linear history in which every commit builds, passes tests and can be stopped on by `git bisect`. The commit message is the pull request's title and description and explains why, in the format in [CONTRIBUTING](../CONTRIBUTING.md#the-commit-on-main). Nothing reaches `main` except through a reviewed pull request.

## Where decisions come from

When sources disagree, they rank in this order (from the [UX decision log](reference/ux-decision-log.md#principles)):

1. Platform requirements that iOS and Android enforce.
2. Apple Human Interface Guidelines on Apple devices; Material 3 and Android design guidance on Android.
3. WCAG 2.2 level AA.
4. Flutter and Dart documentation for how to build each choice.

For code structure, the [Flutter architecture guide](https://docs.flutter.dev/app-architecture/guide) and its [Compass sample app](https://github.com/flutter/samples/tree/main/compass_app) come first, then the [Effective Dart](https://dart.dev/effective-dart) guides.

## Changing this document

An amendment is a pull request that touches only this file and [the decision record](architecture/decisions.md), with the subject `constitution: ...`. It bumps the version (minor for a new or clarified article, major for removing or reversing one), updates the date, and says in the commit body what it changes and why. The owner approves it.
