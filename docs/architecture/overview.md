# Architecture overview

Datebook is one Flutter app for iPhone, iPad, Mac (running the iPad app) and Android. It has no server. This page says how the code is layered and how data moves. [Folder structure](folder-structure.md) says where each file goes, [data model](data-model.md) says what is stored, and [decisions](decisions.md) says why each choice was made.

The layering follows the [Flutter architecture guide](https://docs.flutter.dev/app-architecture/guide) and its [Compass sample app](https://github.com/flutter/samples/tree/main/compass_app), with a pure Dart domain core taken from the [v1 plan](../reference/v1-architecture-plan.md#architecture).

## Layers

```mermaid
flowchart TD
  subgraph UI["UI layer · lib/ui"]
    V[Views<br/>widgets] --> VM[View models<br/>Riverpod notifiers]
  end
  subgraph Domain["Domain · lib/domain (pure Dart)"]
    UC[Use cases]
    CORE[Models · dates · reminder planner · file contract]
  end
  subgraph Data["Data layer · lib/data"]
    R[Repositories] --> S[Services<br/>platform plugins]
    R --> DB[(Drift database)]
  end
  VM --> UC
  VM --> R
  VM --> CORE
  UC --> R
  UC --> CORE
  R --> CORE
```

| Layer | Holds | May import | Must not import |
|---|---|---|---|
| **Views** (`lib/ui/<feature>/widgets/`) | Widgets. Only layout, animation, simple show/hide and navigation logic | Flutter, its own view model, `lib/ui/core/`, domain models | Repositories, services, drift, plugins |
| **View models** (`lib/ui/<feature>/view_models/`) | Turn repository data into UI state; expose actions the view calls | Domain, abstract repositories, `lib/utils/` | Services, drift, plugins, other features' view models |
| **Use cases** (`lib/domain/use_cases/`) | Logic that spans repositories or is reused by several view models | Domain core, abstract repositories and services, `lib/utils/` | Flutter, plugins, drift, UI |
| **Domain core** (`lib/domain/{models,dates,reminders,contract}/`) | Immutable models and pure functions: the date engine, the reminder planner, the file format | `dart:core`, `dart:convert`, `dart:collection`, `package:meta`, `package:freezed_annotation`, `package:uuid`, `lib/utils/` | Everything else, including other domain folders' use cases |
| **Repositories** (`lib/data/repositories/`) | The source of truth for each kind of data; one transaction per write | Domain models, services, the database | UI, other repositories |
| **Services** (`lib/data/services/`) | Thin, stateless wrappers around one platform API each | Plugins, domain models | UI, repositories |
| **Composition root** (`lib/config/`, `lib/main.dart`) | Wires implementations to interfaces | Anything | — |

Rules from the Flutter guide that apply as written:

- One view model per view, and views hold no business logic.
- Repositories never know about each other. Logic that needs two of them goes in a use case.
- Use cases are added only when a view model would otherwise duplicate or tangle logic, not one per screen.

`test/architecture_test.dart` reads every import under `lib/` and fails when a file breaks the table above (C5).

## How data flows

Data flows one way. The database is the only state that matters; everything on screen is derived from it.

1. A repository exposes `Stream`s that drift re-emits whenever a table it reads changes.
2. A view model watches those streams and maps them to an immutable UI state (`freezed`).
3. The view rebuilds from that state.
4. A tap calls a view model method, which calls a repository or use case. The write lands in the database, and step 1 delivers the change.

Nothing caches database rows in memory beyond what a view model holds for its screen, so the UI can't go stale. Empty screens come from counts the database streams, never from stored flags ([v1 plan](../reference/v1-architecture-plan.md#data-model-circles-are-optional)).

## State management and dependency injection

[Riverpod](https://riverpod.dev) does both, without code generation:

- `lib/config/dependencies.dart` declares one provider per repository, service and use case. Tests override these.
- A view model is a `Notifier`, `AsyncNotifier` or `StreamNotifier` subclass in its feature folder, with its provider declared next to it.
- Widgets read view models only through `ref.watch` and `ref.read`; nothing else in `lib/ui/` touches a provider for a repository directly.

## Errors

Errors are values at every boundary ([v1 plan, principle 6](../reference/v1-architecture-plan.md#code-principles)).

- Repository and service methods that can fail for a reason the person can act on return `Result<T>` (`lib/utils/result.dart`, a sealed `Ok` or `Err`).
- Programming errors (a broken invariant) throw and are caught by tests, not handled.
- View models turn an `Err` into a UI state with a localised message and an action. Nothing fails silently, and nothing shows a raw exception.
- There is no crash or analytics SDK (C2). Crashes reach the owner through App Store Connect and Play Console only.

## Time

All date and time logic follows the [date and time guide](../guides/date-and-time.md). In short: occasions are `(year?, month, day)`, "now" comes from the injected `Clock`, and the notification service turns a local wall-clock time into an instant only at the moment of booking.

## Reminders

Reminders are planned by a pure function and booked by a service ([spec 004](../../specs/004-reminders/spec.md)):

```text
cards + settings + now ──► planReminders() ──► List<Reminder> ──► NotificationService.replaceAll()
     (repositories)          (domain, pure)      (text written)        (flutter_local_notifications)
```

The `RebookReminders` use case runs that pipeline on every app start and resume, after any change to cards or reminder settings, and after an import. Rebooking reads the current time zone each time, so travel and daylight saving are handled by the same path. A full year is always booked, so no background task is needed.

## Platform integration

Each platform API sits behind one service: notifications, time zone, contacts, calendar, files and sharing, photos, and the widget snapshot. Only `lib/data/services/` imports plugins. Native code is limited to what Flutter can't do: the iOS WidgetKit and Android Glance widgets, and the iOS haptic generator preparation ([v1 plan decisions](../reference/v1-architecture-plan.md#decisions-from-the-pre-build-review)).

## Navigation

[go_router](https://pub.dev/packages/go_router) defines every route in `lib/routing/`. A notification's payload is a route (for example `/coming-up?month=2027-01`), so opening the app from a digest uses the same path as any other deep link.
