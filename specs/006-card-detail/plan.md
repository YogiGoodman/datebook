# 006. Card detail: plan

**Spec:** [spec.md](spec.md)

## Approach

The detail is its own route, `/card/:occasionId` (FR-001), pushed over Coming up with a `CustomTransitionPage`. The card grows out of its own frame through a `Hero` keyed by the occasion id: the stack's front card carries the hero, and the detail's header card is the other end. The route's animation runs `AppMotion.expand` (0.45s, bounce 0) as a `SpringCurve`, so the flight and the page behind it move as one spring. With Reduce Motion (D23), heroes are turned off (`HeroMode`) and the page fades in and out over `AppMotion.fade` (150ms). A cold start on the route, from a deep link, has no card to grow from, so the page fades in, and Close goes to Coming up focused on that card instead of popping.

Closing has three ways (story 1.2). Close and system back pop the route. Swiping down is a `DetailDismiss` wrapper: a vertical drag moves and shrinks the page with the finger, then either pops (past a quarter of the height, or a downward fling) or springs back with `AppMotion.returnToRest`. The hero flies back from wherever the finger left the card, so it shrinks back into the stack from there.

A `CardDetailViewModel`, a Riverpod family keyed by occasion id, watches the same card, circle and today streams as Coming up. It returns the opened card as a `CardView`, every other date of the card's people (opened first, then in date order, each once; story 1.3) and each person's notes. If the occasion disappears, after a delete or from a stale link, the state is null and the screen leaves. The header (sphere, names, meaning), the dates and the notes share the detail's only scroll view (FR-003); the Close bar and the actions stay put.

The hold menu is native on each platform ([v1 plan](../../docs/reference/v1-architecture-plan.md#stacks-navigation-and-hints), D62). On iOS each stack page is wrapped in `CupertinoContextMenu.builder`; the page draws its visible card only while the menu's animation is above zero, so the system preview lifts the real card while the page stays invisible at rest. On Android a long press opens a `MenuAnchor` at the press point. Both list Edit, Add to circle, Share and Delete, Delete last and red. The detail shows the same four in a row under the dates. Edit, Add to circle and Share are disabled until specs 007, 010 and 013 (FR-004). Delete asks first with the platform's alert ("Delete Mum's birthday?", Cancel and a red Delete) and then calls `CardRepository.deleteOccasion`. Reminders follow on their own, because `RebookReminders` watches the cards.

## Packages

None.

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/routing/routes.dart`, `router.dart` | routing | `Routes.card(occasionId)`, the `/card/:occasionId` route and its transition page |
| `lib/ui/card_detail/view_models/card_detail_view_model.dart` | ui | `CardDetailViewModel` (an `AsyncNotifier` family), `CardDetailState`, `PersonNotes` |
| `lib/ui/card_detail/widgets/card_detail_screen.dart` | ui | Header card, dates, notes, actions, Close; leaves when the card is gone |
| `lib/ui/card_detail/widgets/detail_dismiss.dart` | ui | `DetailDismiss`: swipe down to close, or spring back |
| `lib/ui/card_detail/widgets/detail_transition.dart` | ui | `detailPage(...)`: the spring or the Reduce Motion fade, and `HeroMode` |
| `lib/ui/core/ui/card_hero.dart` | ui | `CardHero`: the shared tag, a straight `RectTween` and the expand spring |
| `lib/config/dependencies.dart` | config | `cardsProvider` and `circlesByPersonProvider`, moved from Coming up's view model so both screens share them |
| `lib/ui/core/ui/card_actions.dart` | ui | `CardAction`, `CardActionsMenu` (Cupertino context menu or `MenuAnchor`), `CardActionsRow`, `confirmDelete` |
| `lib/ui/coming_up/widgets/card_stack.dart` | ui | `Hero` on the front card; the hold menu on each page; `onOpen` wired |
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | ui | Opens `Routes.card` and handles Delete from the hold menu |
| `lib/ui/core/localization/card_words.dart` | ui | `deleteTitle(card)` |
| `lib/ui/core/themes/app_motion.dart`, `app_spacing.dart` | ui | `expandDuration`, `expandCurve`, `dismissShrink`, `AppSizes.dismissFraction`, `AppSizes.menuPreviewFraction` |
| `lib/l10n/app_en.arb` | ui | The messages below |

## Types and signatures

```dart
// lib/routing/routes.dart
abstract final class Routes {
  static const comingUp = '/coming-up';
  static const cardPattern = '/card/:occasionId';
  static String card(String occasionId) => '/card/$occasionId';
}

// lib/ui/card_detail/view_models/card_detail_view_model.dart
@freezed
abstract class PersonNotes with _$PersonNotes {
  const factory PersonNotes({required String name, required String notes}) = _PersonNotes;
}

@freezed
abstract class CardDetailState with _$CardDetailState {
  const factory CardDetailState({
    required CardView card,
    /// The opened card first, then the people's other dates in date order.
    required List<CardView> dates,
    /// Only people with notes; the name is shown when the card has several people.
    required List<PersonNotes> notes,
  }) = _CardDetailState;
}

/// Null when the occasion no longer exists.
final cardDetailViewModelProvider =
    AsyncNotifierProvider.family<CardDetailViewModel, CardDetailState?, String>(...);

// lib/ui/core/ui/card_actions.dart
enum CardAction { edit, addToCircle, share, delete }

/// Wraps [child] so a long press shows the platform's hold menu (D62).
class CardActionsMenu extends StatelessWidget {
  const CardActionsMenu({
    required this.card,
    required this.onSelected,
    required this.builder,
    super.key,
  });
  final CardView card;
  final ValueChanged<CardAction> onSelected;
  /// [lifted] is true while the iOS preview is up, so an invisible page can
  /// draw its card for the preview.
  final Widget Function(BuildContext context, {required bool lifted}) builder;
}

/// The same four actions in the opened card.
class CardActionsRow extends StatelessWidget {
  const CardActionsRow({required this.onSelected, super.key});
  final ValueChanged<CardAction> onSelected;
}

/// True when the person confirmed; nothing is deleted otherwise (C3).
Future<bool> confirmDelete(BuildContext context, CardView card);

/// Actions whose screens exist; the rest are drawn disabled (FR-004).
const enabledCardActions = {CardAction.delete};

// lib/ui/card_detail/widgets/detail_dismiss.dart
class DetailDismiss extends StatefulWidget {
  const DetailDismiss({required this.onDismiss, required this.child, super.key});
  final VoidCallback onDismiss;
  final Widget child;
}
```

## Messages

| Key | English |
|---|---|
| `closeButton` | Close |
| `cardActionEdit` | Edit |
| `cardActionAddToCircle` | Add to circle |
| `cardActionShare` | Share |
| `cardActionDelete` | Delete |
| `cardActionOpen` | Open (the screen-reader hint on a card's tap) |
| `deleteCardTitle` | Delete {names}'s birthday? (by kind, below) |
| `deleteCardBody` | This can't be undone. |
| `cancelButton` | Cancel |
| `detailDates` | Dates |
| `detailNotes` | Notes |
| `deleteFailed` | Couldn't delete. Try again. |

`deleteCardTitle` is an ICU select on the kind: "Delete Mum's birthday?", "Delete Sam & Leah's anniversary?", "Delete the day in memory of Grandad?", or an "other" date's own label as typed ("Delete Mum's Name day?").

## Tokens

| Token | Value | Source |
|---|---|---|
| `AppMotion.expandDuration`, `expandCurve` | 450ms, `SpringCurve(expand)` | D20 (`spring.expand`) |
| `AppSizes.dismissFraction` | 0.25 of the height | Derived; tuned on device |
| `AppMotion.dismissShrink` | 0.2 at a full-height drag | Derived; tuned on device |
| `AppSizes.menuPreviewFraction` | 0.5 of the height | Derived; the iOS menu's card preview |

## Decisions

- **A route, not an overlay.** System back, deep links and the reminder payloads (A6) all work with a route, and `Hero` gives "expands from its own frame" without a custom overlay.
- **The deck's front card carries the hero, not the invisible page.** The page draws nothing, so a hero there would fly an empty box. Only the card at depth 0 gets the tag, so two heroes never share it.
- **Disabled actions, not hidden ones (FR-004).** The menu keeps its final shape and order while its screens are built, the same choice spec 005 made for Settings and Add. A disabled item is dimmed and announced as dimmed.
- **Delete takes the occasion, not the person.** The person stays if they have other dates (spec 003 story 4). People left with no dates are not shown anywhere; spec 007's editor decides whether deleting a last date offers to delete the person too.
- **Other dates in the detail are not tappable.** Moving between a person's dates is not in the spec, so the rows only list them (C1).
- **The stack stays drawn under the detail** (`opaque: false`), so the card grows over it instead of over a blank page. The route's modal barrier already blocks the stack's semantics; a test checks a screen reader can't reach it.
- **Swipe down works at the top of the scroll view.** The Close bar takes the swipe anywhere; inside the scroll view a drag scrolls, and a drag down with the scroll at its top moves the page instead, as a sheet does. Tuned on device if it feels wrong.
- **The iOS preview is scaled to half the screen.** A full card leaves `CupertinoContextMenu` no room for its actions, which fails layout, so the open preview is the card scaled to `AppSizes.menuPreviewFraction` of the height.
- **A menu action runs once the menu has closed.** Opening the Delete confirmation while the iOS menu is still closing trips a framework semantics assertion, so the action waits for the menu route's `completed`.
- **Screen readers get Delete as a card action**, next to Next card and Previous card; disabled actions are not offered.
- **Android's long press plays the system's own feedback** (`Feedback.forLongPress`), as the card states table says ("System"); it is not one of `AppHaptics`' moments.
- **Dates scroll with the notes.** Journey 3 has notes as the only scroll view, but four dates at 200% text on a small phone leave the notes no room or overflow; one shared scroll view keeps a single scrolling area.
- **No notes, no notes section.** An empty heading would only add noise; Edit (spec 007) is where notes are added.
- **Story 3 moved to spec 012** with FR-004's open question, because a phone number needs the contact link that only Import creates (decided in the project thread).

## Test plan

| Requirement or scenario | Test file |
|---|---|
| FR-001 | `test/routing/router_test.dart`: `/card/:id` opens the detail; an unknown id lands on Coming up |
| Story 1.1, 1.2, 1.4 | `test/ui/card_detail/widgets/card_detail_screen_test.dart`: tap opens with a hero; Close, back and swipe down close; a short swipe springs back; Reduce Motion has no hero and a 150ms fade |
| Story 1.3 | `test/ui/card_detail/view_models/card_detail_view_model_test.dart`: two dates of one person, opened first; a couple's dates each once |
| FR-003 | `card_detail_screen_test.dart`: one `Scrollable` in the detail, holding the header, dates and notes; a swipe down on the header at the top closes |
| Story 2.1 | `test/ui/core/ui/card_actions_test.dart`: iOS `CupertinoContextMenu` and Android `MenuAnchor` list the four in order, Delete red and last; Edit, Add to circle and Share disabled |
| Story 2.2 | `card_detail_screen_test.dart`: the same four in the detail |
| Story 2.3 | `card_actions_test.dart` and `coming_up_screen_test.dart`: Cancel deletes nothing; Delete deletes the occasion only and the stack follows |
| Accessibility | `card_detail_screen_test.dart`: tap target and contrast guidelines, 200% text on 320 × 568 with no overflow; the stack page's Open action opens the detail |

## Risks

- **The iOS preview shows the invisible page.** If `CupertinoContextMenu.builder` snapshots the page before `lifted` flips, the preview is blank. The widget test checks the visible card is built once the menu opens; the device check confirms it.
- **The hero and the deck disagree mid-swipe.** A tap only opens when the pager is at rest, so the front card's frame is the hero's start.
- **Feel needs a device.** The dismiss distance and fling speed are Derived and live in tokens.
