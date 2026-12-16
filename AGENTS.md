# AGENTS.md

Guidance for coding agents (and people) working in this repository. Keep it short; the detail lives in `docs/` and `specs/`.

## What this is

Datebook is a Flutter app for iPhone, iPad, Mac (as the iPad app) and Android that keeps birthdays, anniversaries and remembrance days on the device and sends one digest a month. No server, no network calls, no analytics.

## Read before you change anything

1. [`docs/constitution.md`](docs/constitution.md): the rules (C1 to C13). They override everything else.
2. The spec you're working on: `specs/NNN-name/spec.md`, then its `plan.md` and `tasks.md`.
3. [`docs/architecture/overview.md`](docs/architecture/overview.md) and [`docs/architecture/folder-structure.md`](docs/architecture/folder-structure.md) for where code goes.
4. [`docs/guides/date-and-time.md`](docs/guides/date-and-time.md) before touching anything with a date, time, zone or locale format.
5. [`docs/standards/coding.md`](docs/standards/coding.md), [`docs/standards/testing.md`](docs/standards/testing.md) and [`docs/standards/writing.md`](docs/standards/writing.md) before adding or changing any text a person reads.

## Commands

```sh
flutter pub get
dart run build_runner build                                # after changing freezed models or drift tables
dart format lib test testing integration_test
flutter analyze                                            # must report no issues
flutter test                                               # all tests
flutter test test/domain/dates/date_rules_test.dart        # one file
```

## Rules

- Work only on what a spec or task asks for (C1, C6). If a spec is unclear, stop and ask; don't guess. Mark open points `[NEEDS CLARIFICATION: ...]` in the spec.
- Never deviate from a spec silently (C6). Before building anything that differs from the spec, its plan or a decision it cites (such as leaving out part of the card's anatomy), raise it with the owner, wait for an answer, and record the outcome in the spec or the decision log in the same change. Before opening a pull request, check the result against every part the spec names.
- Before acting on a review comment or suggestion, check the roadmap and the later specs (C1, C6). If a later spec or acceptance criterion already covers it, say so and point to it instead of building it early; if none does, raise it as a spec change first.
- Keep layers pointing one way: `ui` → `domain` and repositories → services. `lib/domain/` core is pure Dart (C5). `test/architecture_test.dart` enforces this.
- Never call `DateTime.now()` outside `lib/utils/clock.dart`; never add a `Duration` of days to a date (C4).
- No hard-coded colours, sizes, durations or user-facing strings in widgets (C7, C9). Use tokens in `lib/ui/core/themes/` and `lib/l10n/app_en.arb`.
- Never edit generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/generated/`). Regenerate them.
- Never change the database schema or the `.datebook` format without a migration and its test (C3).
- Never add a package without an entry in `docs/architecture/decisions.md`.
- Comment only what a reader would otherwise get wrong, in one or two lines; the reasoning lives in specs and decisions. See [comments](docs/standards/coding.md#comments).
- Add or update tests with every behaviour change; a bug fix starts with a failing test (C12).
- Update the spec and docs in the same change as the behaviour (C6).
- When a setup, build or device problem is found and solved, update `docs/setup.md` and its troubleshooting table in the same change. Never leave a stale step in the docs.
- One logical change per pull request; it is squash-merged into one commit. Title `area: imperative summary`, description says why. See [`CONTRIBUTING.md`](CONTRIBUTING.md#the-commit-on-main).
