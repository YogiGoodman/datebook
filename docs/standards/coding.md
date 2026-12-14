# Coding standards

The base is [Effective Dart](https://dart.dev/effective-dart) (style, documentation, usage and design) and the Flutter team's [architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations). This page adds only what those leave open or what Datebook decides differently. Naming rules are in [folder structure](../architecture/folder-structure.md#naming).

## Tooling is the first reviewer

- `dart format` with the default 80-column page width. Formatting is never discussed in review.
- `flutter analyze` with zero errors, warnings or infos. `analysis_options.yaml` includes `flutter_lints` and turns on `strict-casts`, `strict-inference` and `strict-raw-types`, plus the extra rules listed there.
- An `// ignore:` comment needs a reason on the same line and is a review question every time.

## Dart

- **Immutable by default.** `final` locals and fields, `const` constructors wherever possible, freezed for models and UI state. Collections exposed from a class are unmodifiable.
- **Null safety means something.** A nullable type says "this can really be absent". Don't use `!` to silence the analyser; handle the null or change the type.
- **Sealed classes and `switch` expressions** for closed sets (`OccasionKind`, `Result`, UI states), so adding a case is a compile error everywhere it matters.
- **Records** for small local groupings; a named class once a shape crosses a file boundary.
- **No `dynamic`** except at a JSON boundary, where it is converted to typed values in the same function.
- **Async.** Every `Future` is awaited, returned or passed to `unawaited()` on purpose. Streams are cancelled in `dispose` or `ref.onDispose`.
- **Extension methods** only for small helpers on types we don't own, kept next to their only user.
- **No global mutable state.** Everything a class needs comes through its constructor or a provider.

## Flutter

- **Small widgets.** A widget that doesn't fit on one screen is split into private widgets in the same file, or public ones in `widgets/`. Prefer a `StatelessWidget` class to a method that returns a widget, so Flutter can skip rebuilds ([performance best practices](https://docs.flutter.dev/perf/best-practices)).
- **`const` widgets** wherever the analyser allows.
- **No hard-coded values in widgets** (C7). Colours, sizes, durations and curves come from `lib/ui/core/themes/`. Strings come from `AppLocalizations`.
- **No `Opacity` widget, blur or `saveLayer` clip on cards** ([D37](../reference/ux-decision-log.md#decision-log)); use colour alpha and rounded fills.
- **Layout from constraints.** Use `LayoutBuilder`, `MediaQuery.sizeOf` and the window size class helper in `lib/ui/core/`. Never branch on device model or "is tablet" (C10).
- **Semantics with the widget.** Every interactive widget gets its label, hint and custom actions where it is built, not later.
- **Platform-adaptive widgets** live in `lib/ui/core/ui/` (for example the Coming up | Circles control). Feature code never checks `Platform.isIOS`; use `Theme.of(context).platform` for look and `defaultTargetPlatform` for behaviour.

## Layers in practice

- A view reads its view model with `ref.watch(fooViewModelProvider)` and calls methods on `ref.read(fooViewModelProvider.notifier)`. It never reads a repository.
- A view model takes what it needs from `ref.watch` on providers in `lib/config/dependencies.dart`, and exposes one immutable state.
- A repository method that writes is one transaction. A repository never calls another repository.
- A service wraps one plugin and holds no state beyond the plugin handle. It translates plugin exceptions into `Err` values.
- Domain functions are pure: same input, same output, no I/O, no clock.

## Errors

- Return `Result<T>` from repository and service methods that can fail for reasons outside the code (permissions, storage, a malformed file).
- Throw only for broken invariants, and let tests catch them.
- Never catch `Object` or `Exception` without turning it into an `Err` the UI shows or a test asserts on.
- User-facing errors come from ARB messages and always say what the person can do next.

## Comments

The specs, plans and decision records hold the reasoning. The code holds the code. A comment is the exception, written only when a careful reader would otherwise get something wrong. This follows the [Linux kernel](https://www.kernel.org/doc/html/latest/process/coding-style.html#commenting) ("never try to explain how your code works in a comment"), the Flutter repository's [avoid useless documentation](https://github.com/flutter/flutter/blob/master/docs/contributing/Style-guide-for-Flutter-repo.md#avoid-useless-documentation) and [refactor the code when the documentation would be incomprehensible](https://github.com/flutter/flutter/blob/master/docs/contributing/Style-guide-for-Flutter-repo.md#refactor-the-code-when-the-documentation-would-be-incomprehensible), and Effective Dart's [avoid redundancy with the surrounding context](https://dart.dev/effective-dart/documentation#avoid-redundancy-with-the-surrounding-context).

### Before writing one

1. Can a better name, type or smaller function say it? Do that instead.
2. Is it already in a spec, plan or decision? Cite the id (`D71`, `FR-004`, `A12`) and stop.
3. Would a reader who knows Dart and has read the spec get it wrong without it? Only then write it.

### Doc comments (`///`)

- Only where they add what the name and signature don't: a rule, a unit, an edge case, when it returns null, or the decision it follows. Most declarations need none. Datebook is an app, not a published package, so `public_member_api_docs` stays off.
- One sentence, two at most. Start it as [Effective Dart](https://dart.dev/effective-dart/documentation#doc-comments) says: a noun phrase for types and values, "Whether" for booleans, a third-person verb for functions.
- No restating the name ("The year." on `year`), no parameter lists, no code samples, no Markdown headings.

### Inside a function

None, except one line warning about something surprising that the code can't make obvious, such as a platform bug, with its link.

### Never

- Commented-out code, or a history of the code ("was X, now Y", "fixed by"). Git has the history.
- Banners, dividers, section headers, file headers or licence blocks.
- Notes to a reviewer or agent, step narration ("Step 1", "Now we…"), questions, or author names.
- A `TODO` without an issue or task: `// TODO(#12): ...`.
- Comments inside a test case. Its name says what it checks and which scenario (`'S1.3 29 February is 28 February in 2027'`).

`// ignore:` needs its reason on the same line. ARB `@` descriptions are for translators and are always written.

## Imports

- Package imports (`package:datebook/...`) everywhere in `lib/` and `test/`, never relative imports that climb out of a folder (`always_use_package_imports`).
- Order: `dart:`, then `package:` third-party, then `package:datebook/`, each group sorted (`directives_ordering`).
- Import only what the layer rules allow ([overview](../architecture/overview.md#layers)).

## Dependencies

- Add a package only with an entry in [decisions](../architecture/decisions.md) (C1). Prefer packages published by the Dart and Flutter teams, then widely used, actively maintained ones with a verified publisher.
- Pin with caret ranges in `pubspec.yaml`; commit `pubspec.lock`.
- Upgrade dependencies in their own pull request, never mixed with features.

## Performance

- Only the front card and the two behind it are built ([performance budget](../reference/ux-decision-log.md#performance-and-battery-budget)).
- Photos are resized on save and decoded at display size (`cacheWidth`).
- Profile in DevTools on the slowest test device before a release, with Reduce Motion both on and off.
