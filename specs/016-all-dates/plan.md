# 016. All dates: plan

**Spec:** [spec.md](spec.md)

## Approach

The owner's third review replaced the grouped list below with month stacks; see the spec's section for it. `AllDatesList` builds each month as a `Column` whose cards show a 64pt peek (scaled with the text) through an `OverflowBox`, later cards lying on top, one whole.

All dates is a view over the cards Coming up already holds. It adds no data, no query and no package. It shows in place of the cards when the bar's toggle is on (D121).

- **The toggle** (FR-001, D121) goes into `BottomBar` as `onAllDates` with `allDates`, between the counter and Search: a plain `IconButton` showing `CupertinoIcons.calendar`, or `CupertinoIcons.rectangle_stack` while All dates shows, with no tint; tooltip "All dates" or "Cards". While it is on the counter says "N dates". It hides with no cards, as Search does.
- **In place** (D121): `ComingUpScreen` keeps `_allDates` and shows `AllDatesView` in place of the card stack, which stays built in an `Offstage`, so it comes back where it was. Picking a search result turns it off and moves the stack. The sheet, its route and its ✕ bar are gone.
- **The list** (FR-002, FR-003) is a lazy `ListView` with one item per month: `GroupHeader` ("JANUARY 2027" from `DateFormat.yMMMM`, upper-cased on iOS as grouped headers are, title case on Android as Material list subheaders are) over the month's rows in one `FieldGroup`, the forms' grouped style. Months are built as they scroll in, so 200 cards scroll smoothly (SC-002).
- **A row** (story 1.3, FR-004): `Face` at 52pt with a 3pt ring in the card's colour, or the two-face cluster for a couple (D107); the names in body bold; one secondary line from `CardWords` (age when the year is known, else the kind or label, then the short date and weekday); and the countdown in a capsule filled with the card's colour and its ink, "Today", "Tomorrow" or "N days". From the first accessibility text size the capsule moves under the line.
- **The tap** (story 2, D119) opens the card in place: `AllDatesList` keeps each month's open card, the last by default (`DateStack.firstOpen`). Each card is a `_Slot` render box that lays out the whole card and shows its top, from the peek to all of it, clipped to the card's shape; a slot that isn't last gives up its corner's height so the next card covers the rounded edge with no gap. A `TweenAnimationBuilder` on `AppMotion.expandCurve` (none with Reduce Motion) drives the opening and the folding card together.
- **The switch** (FR-001, D122): `ComingUpScreen` plays one `AnimationController` on each toggle. To All dates, over `AppMotion.expandDuration`, the view fades in over the first 40% while each month's open card slides down one peek into place with `StackEntering` (`peeks: 1`, staggered by month as a circle's people are). Back to the cards, the `Deck` plays `turningIn`: the card behind the front, then the deck, turn in as the riffle's last two pages, with `RiffleTiming.forCards(AppMotion.turnInPages)` (D65); the tree keeps one shape throughout so the deck's pages keep their place. Reduce Motion plays a 150ms fade only. Picking a search result skips it.
- **Accessibility** (FR-005): each row is one `Semantics` node, a button, labelled from `CardWords.sentence` with the countdown; headers carry `header: true`.
- **Jump to a month** retires (owner, 16 December 2026): `MonthJumpSheet` and `onJump` are removed; the counter stays as a position marker, and the dots keep their previous/next taps (D57). Spec 011 story 2 is marked as replaced by this spec.

## Files

| Path | Layer | What |
|---|---|---|
| `lib/ui/all_dates/view_models/all_dates_view_model.dart` | ui | Groups `cardsProvider` by month into `MonthSection(month, rows)` |
| `lib/ui/all_dates/widgets/all_dates_view.dart` | ui | The view, headers and month stacks |
| `lib/ui/coming_up/widgets/bottom_bar.dart` | ui | The All dates toggle; `onJump` removed |
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | ui | Opens All dates, jumps to the picked card |
| `lib/ui/coming_up/widgets/month_jump_sheet.dart` | ui | Removed |
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | ui | The in-place switch (D121) and its motion (D122) |
| `lib/ui/core/ui/deck/deck.dart` | ui | `turningIn`: the deck coming back as the riffle's last two pages (D65, D122) |
| `lib/l10n/app_en.arb` | l10n | `allDatesButton` (the button and the title), `allDatesDays`, `allDatesWhen`, `allDatesLine`; "Today" and "Tomorrow" reuse the card's countdown words; the month jump's strings go |

## Tests

| Story | File | Test names |
|---|---|---|
| Story 1 | `test/ui/all_dates/all_dates_view_model_test.dart` | `'S1.2 dates group by month, soonest first'`, `'S1.2 empty months are left out'` |
| Story 1 | `test/ui/all_dates/all_dates_view_test.dart` | `'D121 the toggle shows every date in place'`, `'S1.3 a row shows the line and the countdown'`, `'S1.4 today says Today, tomorrow Tomorrow'`, `'29 February shows on the 28th in a common year'`, `'a couple shows both names'`, `'no cards, no calendar button'`, `'FR-005 a row reads as one sentence; months are headers'` |
| Story 2 | `test/ui/all_dates/all_dates_view_test.dart` | `'S2.1 a row moves the stack to its card'`, `'D121 Cards goes back to the stack where it was'`, `'D121 a search result goes back to the cards, at it'`, `'D122 Cards turns the stack in like a page, at its card'`, `'D122 All dates: only the first open card rises in'`, `'D122 with Reduce Motion, the switch only fades'` |
| Goldens | `test/goldens/all_dates_golden_test.dart` | light and dark, iOS and Android, 200% text |

## Risks

- A long list in a sheet: a full-height page like Settings avoids a drag-to-dismiss fighting the list's scroll.
