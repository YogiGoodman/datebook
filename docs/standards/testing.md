# Testing standards

Tests are how Datebook proves each spec's acceptance criteria. Every acceptance scenario in a spec maps to at least one test, and the test's name says which (`FR-004`, `SC-002`, or `S1.3` for story 1, scenario 3). The approach follows the Flutter [testing recommendations](https://docs.flutter.dev/app-architecture/recommendations#testing) and [Compass](https://github.com/flutter/samples/tree/main/compass_app/app/test).

## The suite

| Kind | Where | What it covers | Runs |
|---|---|---|---|
| Unit | `test/domain/`, `test/utils/` | Date engine, reminder planner, file contract, use cases with fakes | Every push |
| Repository | `test/data/repositories/` | Drift repositories against an in-memory database | Every push |
| Migration | `test/data/database/` | Upgrading from every schema in `drift_schemas/` | Every push |
| View model | `test/ui/<feature>/` | State changes from fake repositories | Every push |
| Widget | `test/ui/<feature>/` | Layout, semantics, text scaling, empty states | Every push |
| Golden | `test/goldens/` | Cards and shared components in light, dark, and 200% text | Every push (Linux reference images) |
| Architecture | `test/architecture_test.dart` | Layer imports and banned patterns | Every push |
| Integration | `integration_test/` | Journeys end to end, notifications booked | Before each release, on devices |

## Rules

- **Test behaviour, not wiring.** Use fakes from `testing/fakes/` (A15). A fake repository really stores data in memory, so a test checks what the person would see.
- **No real time.** Inject `FixedClock`. See the [date and time guide](../guides/date-and-time.md#testing-dates).
- **No real platform.** Services are faked in unit and widget tests; real plugins run only in `integration_test/`.
- **Builders for data.** `testing/builders/` makes valid models with defaults, so each test states only what matters to it.
- **One reason to fail.** Each test checks one behaviour. Names read as sentences: `'29 February falls on 28 February in 2027'`.
- **Bugs start red.** A fix lands with a test that failed before it (C12).
- **Deterministic.** No sleeps, no order dependence, no network.

## Coverage

- `lib/domain/` and `lib/utils/`: every line and branch. These are pure functions, so there is no excuse.
- Repositories and view models: every public method and every `Err` path.
- Widgets: every screen has a smoke test at the default and largest text size, and a semantics test for its actions.

Coverage is a floor, not the goal. `flutter test --coverage` runs in continuous integration and the report is attached to the run.

## Accessibility checks in tests

Every screen's widget test includes:

- `meetsGuideline(androidTapTargetGuideline)` and `meetsGuideline(iOSTapTargetGuideline)`.
- `meetsGuideline(labeledTapTargetGuideline)` and `meetsGuideline(textContrastGuideline)`.
- A pump at `TextScaler.linear(2.0)` on a 320 × 568 logical-pixel window with no overflow errors.

These are the [Flutter accessibility testing](https://docs.flutter.dev/ui/accessibility/accessibility-testing) guidelines, applied as code.

## Golden tests

- Built-in `matchesGoldenFile`, no extra package (C1).
- Reference images are generated on Linux in continuous integration's Flutter version, with the Ahem test font, so they are stable across machines.
- Update them with `flutter test --update-goldens test/goldens` and review the image diff in the pull request.
- Golden test files start with `@Tags(['golden'])`. On a Mac or Windows run `flutter test --exclude-tags golden`; CI runs them.

## Running tests

```sh
flutter test                                   # everything
flutter test test/domain/dates                 # one folder
flutter test --plain-name '29 February'        # matching tests
flutter test --exclude-tags golden             # everything but goldens (macOS, Windows)
TZ=Pacific/Kiritimati flutter test test/domain # another process time zone
```
