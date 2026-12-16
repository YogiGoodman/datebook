# 005. Coming up: plan

**Spec:** [spec.md](spec.md)

## Approach

The stack is two layers in one `Stack`, the shape the [v1 plan](../../docs/reference/v1-architecture-plan.md#stacks-navigation-and-hints) describes:

1. **A `PageView` on top** gives the paging, physics and screen-reader paging. Its pages are the card's size and draw nothing visible: each page is the card's `Semantics` node (one sentence, Next card, Previous card, Open) and its press and focus target, holding an invisible, laid-out copy of the card (`Visibility.maintain`). The copy is what a finger scrolls at large text sizes (the drawn card mirrors its offset) and, on the closing card, what Back to today's tap lands on. `DeckPhysics` does the snapping itself (`pageSnapping: false`) so a committed swipe settles with `AppMotion.settle` and a cancelled one returns with `AppMotion.returnToRest`. The pager's item count is the number of cards plus one; the last index is the closing card.
2. **The deck underneath** is drawn from `PageController.page` alone. `placeCard` is a pure function from a card's index and the page value to its offset and depth mix, or to nothing when the card isn't built (FR-001, FR-002). The deck is wrapped in `ExcludeSemantics`, because the pages already carry the semantics.

Bouncing and stretching come from the platform's default physics (D56). On iOS the page value runs past the ends and `deckShift` moves the whole deck with it. On Android a `StretchingOverscrollIndicator` wraps both layers, so the deck stretches, not the invisible pages; the `PageView`'s own indicator is turned off with a `ScrollConfiguration`.

Going back to today is a separate overlay driven by one `AnimationController`: `RiffleTiming` gives each dealt card its start time, and `riffleAngle` its turn from 95° to flat. On completion the pager `jumpToPage(0)`s and `AppHaptics.riffleLanded` plays. A pointer down anywhere on the screen stops the riffle and jumps straight to the first card. With Reduce Motion (`MediaQuery.disableAnimationsOf`), a 150ms `FadeTransition` swaps the deck instead. The iOS status-bar tap reaches the screen through `WidgetsBindingObserver.handleStatusBarTap`, which `Scaffold` also uses; the pager is not the primary scroll controller, so `Scaffold` itself does nothing.

The view model turns the card and circle streams and today's date into an immutable list of `CardView`s in date order. Today comes from a `WatchToday` use case: today now, again at each local midnight, and on resume if the date moved ([date and time guide](../../docs/guides/date-and-time.md#when-the-day-changes-while-the-app-is-open)). Words are written by `CardWords` in `lib/ui/core/localization/`, from ARB messages, so the view model holds facts and no text.

## Packages

```sh
flutter pub add cupertino_ui
```

`material_ui` already depends on it; the segmented control on iOS (`CupertinoSlidingSegmentedControl`) needs it as a direct dependency. Recorded as A20 in [decisions](../../docs/architecture/decisions.md).

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/domain/dates/upcoming.dart` | domain | `Upcoming` and `upcoming(cards, today)`: next occurrence, days away and count for each card, in date-then-names order (FR-004) |
| `lib/domain/use_cases/watch_today.dart` | domain | `WatchToday`: a stream of today's `LocalDate` from the clock, a midnight timer and resumes |
| `lib/config/dependencies.dart` | config | `appResumesProvider` (an `AppLifecycleListener` as a stream), `watchTodayProvider`, `todayProvider` |
| `lib/routing/routes.dart`, `router.dart` | routing | `ComingUpFocus` parsed from `?month=` or `?card=` and passed to `ComingUpScreen` |
| `lib/ui/coming_up/view_models/coming_up_view_model.dart` | ui | `ComingUpViewModel` (an `AsyncNotifier`), `ComingUpState`; `markHintSeen()` |
| `lib/ui/core/ui/card_view.dart` | ui | `CardView` and `CircleMark`, shared by every screen that draws a `DateCard` |
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | ui | Segmented control, card area, bottom bar; status-bar tap; first-run nudge |
| `lib/ui/coming_up/widgets/card_stack.dart` | ui | The `PageView`, the deck, the left-pile tap target, overscroll (since spec 010, Coming up's cards on the shared `lib/ui/core/ui/deck/deck.dart`) |
| `lib/ui/core/ui/deck/deck_physics.dart` | ui | `DeckPhysics`: one page per swipe, settle or return springs |
| `lib/ui/core/ui/deck/stack_layout.dart` | ui | `StackGeometry`, `CardPlacement`, `placeCard`, `deckShift`, `paintOrder` (pure) |
| `lib/ui/core/ui/deck/riffle.dart` | ui | `RiffleTiming`, `riffleAngle` (pure) and `RiffleOverlay` |
| `lib/ui/coming_up/widgets/bottom_bar.dart` | ui | Settings, `PageDots`, Add |
| `lib/ui/core/ui/date_card.dart` | ui | `DateCard`: header, sphere, name, footer; pressed and focused states; compact-height layout |
| `lib/ui/core/ui/face_sphere.dart` | ui | `FaceSphere`: initials on a two-tone fill of the card's hue |
| `lib/ui/core/ui/date_tile.dart` | ui | `DateTile`: short month over day |
| `lib/ui/core/ui/circle_mark.dart` | ui | `CircleMarkLabel`: dot, name and "+N" |
| `lib/ui/core/ui/closing_card.dart` | ui | `ClosingCard` with its dot pattern painter |
| `lib/ui/core/ui/empty_card.dart` | ui | `EmptyCard`: label, line, one primary and at most one secondary action |
| `lib/ui/core/ui/page_dots.dart` | ui | `PageDots`: dots up to seven, "3 of 48" above; tap either side |
| `lib/ui/core/ui/segmented_switch.dart` | ui | `SegmentedSwitch`: Cupertino on iOS, `SegmentedButton` elsewhere |
| `lib/ui/core/ui/card_size.dart` | ui | `cardRect(area, behindCount:)`, `behindCountFor(height)` and `WindowClass` from `AppBreakpoints` |
| `lib/ui/core/ui/card_surface.dart` | ui | `CardSurface`: the shared fill, radius, shadow, hairline, pressed and focused states |
| `lib/ui/core/ui/neutral_card.dart` | ui | `neutralCardColors`: fill, ink and hairline of the closing and empty cards |
| `testing/harness.dart` | testing | `pumpComponent` and the golden variants (light, dark, 200%) |
| `lib/ui/core/localization/card_words.dart` | ui | `CardWords`: countdown, meaning, detail, tile month and day, circle label, initials and the screen-reader sentence |
| `lib/ui/core/localization/formatting.dart` | ui | `joinNames` and `dateLocaleFor`, shared with `ReminderCopyL10n` |
| `lib/ui/core/themes/app_haptics.dart` | ui | `AppHaptics`: `threshold`, `saved`, `selection`, `riffleLanded` |
| `lib/ui/core/themes/app_spacing.dart`, `app_colors.dart`, `app_motion.dart` | ui | The new tokens below |
| `lib/l10n/app_en.arb` | ui | The messages below; `comingUpPlaceholder` removed |
| `testing/builders/builders.dart` | testing | `aCard(...)` for an `OccasionCard` with people |

## Types and signatures

```dart
// lib/domain/dates/upcoming.dart
final class Upcoming {
  const Upcoming({required this.card, required this.on, required this.daysAway, this.count});
  final OccasionCard card;
  final LocalDate on;          // next occurrence, 29 February rule applied
  final int daysAway;          // 0 is today
  final int? count;            // countAt; null for memorial or unknown year
}

/// One entry per card, ordered by [Upcoming.on], then names joined in card
/// order (case-insensitive), then occasion id.
List<Upcoming> upcoming(List<OccasionCard> cards, LocalDate today);

// lib/domain/use_cases/watch_today.dart
class WatchToday {
  WatchToday({required this._clock}); // called as WatchToday(clock: ...)
  /// Emits today at once, at every local midnight, and after a resume when
  /// the date has changed. Never emits the same date twice in a row.
  Stream<LocalDate> call({required Stream<void> resumes});
}

// lib/routing/routes.dart
sealed class ComingUpFocus {
  static ComingUpFocus? parse(Map<String, String> query); // null when absent or malformed
}
final class FocusMonth extends ComingUpFocus { const FocusMonth(this.year, this.month); ... }
final class FocusCard extends ComingUpFocus { const FocusCard(this.occasionId); ... }

// lib/ui/coming_up/view_models/coming_up_view_model.dart
@freezed
abstract class CircleMark with _$CircleMark {
  const factory CircleMark({required String name, required CardColor color}) = _CircleMark;
}

@freezed
abstract class CardView with _$CardView {
  const factory CardView({
    required String occasionId,
    required OccasionKind kind,
    required List<String> names,
    required CardColor color,       // the first person's
    required LocalDate on,
    required int daysAway,
    int? count,
    String? label,
    required List<CircleMark> circles, // union over the card's people, by circle position
  }) = _CardView;
}

@freezed
abstract class ComingUpState with _$ComingUpState {
  const factory ComingUpState({
    required List<CardView> cards,
    required LocalDate today,
    required bool hintPending,       // hint.pagingSeen is false
  }) = _ComingUpState;

  /// The page for [focus]: the card, else the first card on or after the
  /// month, else 0 (story 5).
  int pageFor(ComingUpFocus? focus);
}

class ComingUpViewModel extends AsyncNotifier<ComingUpState> {
  Future<void> markHintSeen();
}
final comingUpViewModelProvider = AsyncNotifierProvider<ComingUpViewModel, ComingUpState>(...);

// lib/ui/core/ui/deck/stack_layout.dart
@immutable
final class StackGeometry {
  const StackGeometry({required this.cardSize, required this.leftPileX, required this.behindCount});
  // behindCount is 2, or 1 under 480pt tall (story 6.4)
}

@immutable
final class CardPlacement {
  const CardPlacement({required this.offset, required this.depthMix});
  final Offset offset;     // from the front card's rest position
  final double depthMix;   // 0 is the card's own colour, 1 is the page colour
}

/// Null when the card at [index] is not built at [page] (FR-002).
CardPlacement? placeCard({required int index, required double page, required StackGeometry geometry});

/// Built cards, bottom first.
List<int> paintOrder({required double page, required int itemCount, required StackGeometry geometry});

/// How far the whole deck moves while the page runs past either end (iOS bounce).
double deckShift({required double page, required int lastIndex, required double pageWidth});

// lib/ui/core/ui/deck/riffle.dart
@immutable
final class RiffleTiming {
  /// For [dealt] cards, at most 8; the gap shrinks so [total] ≤ 450ms (FR-009).
  factory RiffleTiming.forCards(int dealt);
  final int dealt;
  final Duration gap;
  final Duration total;
  /// Angle in degrees, 95 to 0, of dealt card [k] (0 is the newest) at [elapsed].
  double angle(int k, Duration elapsed);
}

/// The pages a riffle from [front] deals, newest first, ending on the first card.
List<int> riffleIndices(int front);

// lib/ui/core/localization/card_words.dart
final class CardWords {
  CardWords(AppLocalizations strings, String dateLocale);
  factory CardWords.of(BuildContext context); // device region for dates
  String countdown(int daysAway);
  String meaning(CardView card);
  String detail(CardView card);
  String tileMonth(LocalDate on);       // DateFormat.MMM, upper case
  String tileDay(LocalDate on);         // DateFormat.d
  String? circleLabel(CardView card);   // "Family", "Family +1", or null
  String sentence(CardView card);       // FR-003
  static String initials(List<String> names);
}
```

### Placement

`d = index − page`, with `page` clamped to `[0, lastIndex]` (`deckShift` handles the rest).

| `d` | Built | Offset | Depth mix |
|---|---|---|---|
| `d ≥ 3` (or `≥ 2` with one behind) | No | | |
| `1 ≤ d < 3` | Yes | y from −16 (d = 1) to −30 (d = 2), held at −30 beyond | 0.25 to 0.5, held at 0.5 |
| `0 ≤ d < 1` | Yes | y from 0 to −16 | 0 to 0.25 |
| `−1 < d < 0` | Yes | x from 0 to `leftPileX`, y 0 | 0 (a moving card keeps its colour, D55) |
| `d = −1` | Yes | x `leftPileX` | 0.4 |
| `−2 < d < −1` | Yes, under the arriving card | x `leftPileX` | 0.4 |
| `d ≤ −2` | No | | |

`leftPileX` puts the card's right edge 18pt from the window's left edge (D55). Paint order: cards ahead from the furthest to the front, then the left pile from the oldest to the moving card, so the moving card is always on top. The closing card is placed like any other card and has no depth mix of its own.

### Tokens

| Token | Value | Source |
|---|---|---|
| `AppSizes.stackEdgeNear`, `stackEdgeFar` | 16, 30 | D16, D55 |
| `AppSizes.leftPileVisible` | 18 | D55 |
| `AppSizes.hintNudge` | 28 | D58 |
| `AppSizes.focusRing`, `focusGap` | 3, 4 | [Card states](../../docs/reference/ux-decision-log.md#the-card) |
| `AppSizes.dotsHeight` | 48 | [Card](../../docs/reference/ux-decision-log.md#the-card) |
| `AppSizes.maxDots` | 7 | D72 |
| `AppSizes.riffleMaxCards` | 8 | Spec 005 |
| `AppBreakpoints.compactHeight` | 480 | [Layout](../../docs/reference/ux-decision-log.md#layout) |
| `AppDepth.near`, `far`, `leftPile` | 0.25, 0.5, 0.4 | Derived from D55; tuned on device |
| `AppDepth.pageTint` | 0.12 | Derived; tuned on device |
| `AppDepth.pressedDarken` | 0.08 | D24 |
| `AppColors.closingCardLight`, `closingCardDark` | `#FBFAF7`, `#1C1C1E` | D64 |
| `AppColors.segmentTrackAlpha`, `closingButtonAlpha` | 0.06, 0.10 | D75 |
| `AppMotion.riffleTurnDegrees` | 95 | D65 |
| `AppMotion.riffleCurve`, `rifflePerspective` | ease-out, 0.001 | D65; the perspective is Derived and tuned on device |
| `AppDepth.tile`, `hairline`, `inactiveDot` | 0.5, 0.12, 0.3 | Derived; the date tile, the neutral cards' edge, unselected dots |
| `AppDepth.sphere*` | 0.55 to 0.70 light, 0.15 to 0.20 dark | D82 |
| `AppColors.sphereInitials`, `shade` | white, black | D05, D24 |

Values marked Derived get decision log rows D80 to D83 in the same pull request.

### ARB messages

```json
"comingUpTab": "Coming up",
"circlesTab": "Circles",
"countdownToday": "Today",
"countdownTomorrow": "Tomorrow",
"countdownDays": "{count, plural, =1{In 1 day} other{In {count} days}}",
"meaningBirthdayCount": "Turns {count}",
"meaningAnniversaryCount": "{count, plural, =1{1 year} other{{count} years}}",
"kindBirthday": "Birthday",
"kindAnniversary": "Anniversary",
"kindMemorial": "In memory",
"detailWithKind": "{kind} · {weekday}",
"circleMarkMore": "{name} +{count}",
"cardSentence": "{names}, {meaning}, {date}, {countdown}",
"cardSentenceWithCircle": "{names}, {meaning}, {date}, {countdown}, {circle}",
"cardActionNext": "Next card",
"cardActionPrevious": "Previous card",
"cardActionOpen": "Open",
"pageCounter": "{index} of {count}",
"pageDotsLabel": "Card {index} of {count}",
"closingTitle": "That's everyone for the next 12 months",
"closingCount": "{count, plural, =1{1 date} other{{count} dates}}",
"backToToday": "Back to today",
"emptyTitle": "No dates yet",
"emptyLine": "Add a birthday, an anniversary or a day to remember.",
"addCard": "Add a card",
"importFromContacts": "Import from Contacts",
"settings": "Settings",
"add": "Add"
```

`names` reuses `namesTwo` and `namesMany` from spec 004. `date` in the sentence is `DateFormat.MMMMEEEEd`; `weekday` is `DateFormat.EEEE`.

## Decisions

- **Two layers, not a transformed `PageView`.** A `PageView` only builds the pages that intersect its viewport, so cards two behind would never exist. Pages carry semantics and input; the deck carries pixels.
- **Threshold haptic.** The card states table said "None" at the threshold while D29 and the haptics table say light impact. D29 wins; the table cell is corrected in this pull request. It fires when `PageView.onPageChanged` reports a change during a drag, not for dots, actions or the riffle.
- **Flutter's own haptics.** `HapticFeedback.lightImpact` gives iOS its light impact and Android `VIRTUAL_KEY`; `successNotification` gives Android `CONFIRM`. That is close enough to `GESTURE_THRESHOLD_ACTIVATE` to skip a platform channel. `AppHaptics` is the one place to change if device testing disagrees.
- **Today is a stream.** A `Timer` to the next local midnight is reset on every emission and resume, so a clock or zone change is picked up at the next resume at the latest.
- **Controls whose screens don't exist yet are disabled** (`onPressed: null`), so the layout is final now and each later spec only wires a callback.
- **One behind under 480pt tall.** The layout table's compact-height rule, kept for Android phones in landscape; iPhone is portrait only (spec 001).
- **Invisible copies on the pages.** Painting is skipped for them, so they cost layout only, and the drawn deck stays free of `Opacity` (FR-008). The alternative, drawing the deck on top, would let the cards' own scroll views swallow the drags the pager needs.
- **A day change on the first card stays on the first card.** Otherwise the stack keeps the same card in front when cards change, so a card passing at midnight while you're looking at a later one doesn't move you. `ComingUpState` carries `today` to tell the two apart.
- **The Android segmented button** is styled ink-on-track like the rest of the page, because Material's default selected colours fail text contrast against the page neutral.
- **A long riffle still lands on today.** Past eight cards the riffle deals the seven before the front and then the first card, so the card that lands is always today's.
- **The stack owns the riffle.** `CardStackState.backToToday` and `interrupt` are reached through a `GlobalKey` from the screen's three triggers and its pointer listener; the overlay draws over the card rect and ignores input, so the touch that interrupts also reaches the pager.
- **Reduce Motion fades the old front card out** over the first card, already in place. The landing haptic still plays, since D76 is feedback and not motion.
- **UX log corrections.** The layout table still said 20pt margins and 440pt, from before D73 and D74; the haptics table had three moments, from before D76. Both are corrected here.

## Test plan

| Requirement or scenario | Test file |
|---|---|
| FR-004, story 1.1, 1.4, 1.5, edge cases | `test/domain/dates/upcoming_test.dart` |
| Story 1.3 | `test/domain/use_cases/watch_today_test.dart` (fake clock, `tester.pump` past midnight, a resume) and `coming_up_screen_test.dart` |
| Story 1.2, 1.6, card words | `test/ui/core/localization/card_words_test.dart` |
| FR-001, FR-002, FR-008 | `test/ui/core/ui/deck/stack_layout_test.dart`: every row of the placement table, built count at rest and mid-swipe |
| FR-009, story 3.2 timing | `test/ui/coming_up/widgets/riffle_test.dart` |
| Stories 2 to 6 | `test/ui/coming_up/widgets/coming_up_screen_test.dart` with `fakeAppOverrides` |
| FR-003 | `coming_up_screen_test.dart`: `tester.getSemantics` matches the sentence and the three actions |
| FR-006 | `test/ui/core/ui/circle_mark_test.dart` |
| FR-007, story 4.2 | `test/ui/coming_up/view_models/coming_up_view_model_test.dart` and the screen test |
| Story 5 | `test/routing/router_test.dart` and `ComingUpState.pageFor` in the view model test |
| Story 6 | `test/ui/core/ui/card_size_test.dart` and the screen test at 320, 390, 700 and 1024 wide, 400 tall, and 200% text; `test/ui/core/ui/date_card_test.dart` for long names (6.5, 6.6) |
| Haptics | Screen test reading `SystemChannels.platform` calls |
| SC-002 | `test/goldens/` for each shared component, light, dark, 200% |
| SC-003 | Manual: profile build on the GrapheneOS phone, recorded in the pull request |

- **Tests and Riverpod 3 pausing.** A provider nobody listens to is paused, so view model tests `container.listen` before reading `.future`; widget tests that await the cancel of a broadcast subscription hang in `testWidgets`, so they cancel without awaiting.

## Risks

- **The deck and the pages drift apart.** Both read the same controller, and the screen test drags and checks the front card's position after every frame of a settle.
- **Goldens differ between machines.** References are made on Linux in CI, as [testing](../../docs/standards/testing.md#golden-tests) says; a Mac contributor runs them with `--update-goldens` only in CI.
- **Feel needs a device.** Spring values, depth mixes and the riffle are Derived and get tuned on a phone. Each lives in one token.
