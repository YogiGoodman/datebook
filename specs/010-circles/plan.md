# 010. Circles: plan

**Spec:** [spec.md](spec.md)

## Approach

Circles is the second side of the segmented control on the home screen, enabled by this spec. Choosing it cross-fades Coming up's stack to a stack of circle cards (200ms, the navigation model's "two peers, not a hierarchy"). The bottom bar and the segmented control stay where they are. Both sides stay built, the hidden one faded out and inert, so each keeps its place across the switch.

**The circles stack** is Coming up's stack. `CardStack` becomes a deck that takes any card: its paging, piles, riffle, haptics and screen reader actions are written once and used by both sides (FR-003, spec 005 FR-001 to FR-003). Coming up passes person cards. Circles passes circle cards, in the circles' order.

**A circle card** has the same size, radius and surface as a person card, in the circle's colour (FR-001, D60):

- the group icon and "Circle · N people" at the top;
- in place of the face, a 2 × 2 tile of up to four members' spheres, as an iOS app folder;
- the circle's name at the name's size (34pt).

It never shows one large sphere. With no circles, the stack is one intro card: one line on what circles are for, and New circle (story 1.1, D49). It is an `EmptyCard`, as the welcome is (D48).

**New circle** is a sheet, like the editor (`sheetPage`), with ✕, the title "New circle" and Create (story 1.2, D50, D96, D97). It holds:

- a name field with the suggested names under it as one-tap choices (Family, School, University, Work), so a tap fills the name;
- the people, as a grid of spheres with names, each a toggle with a tick.

Create is dimmed until there is a name (story 1.3). Created, the sheet closes and the new circle is in front.

**Inside a circle** (story 2) is a route of its own, `/circles/:circleId`. The system back actions then work as they do everywhere, and the screen reader hears a new screen.

- **Opening.** The circle card flies into a lid at the top as a `Hero` with `transitionOnUserGestures` (D39). The people's cards slide out beneath it with 30ms of stagger for the first five (D43).
- **The lid** shows the circle's name and count. It has Back on the leading side and Edit on the trailing side, as the bar buttons are drawn (D97, D118).
- **The people** are a `DateStack` (`lib/ui/core/ui/date_stack.dart`, shared with All dates), soonest first, one card open, the last at first (D120). It scrolls when it is taller than the screen.
- **Back.** Back, a tap on the lid, the iOS edge swipe and Android's predictive back all pop the route (D42). A route's animation reverses from wherever it is, so an interrupted open or close turns round without waiting (D44).
- **Reduce Motion** turns the open and the close into a 150ms cross-fade (D43).

**Pulling a card out** (story 2.2) opens that person's card as the opened card (spec 006), springing from its frame in the pile, as a card opens from any stack. Its Close, a swipe down or a tap on the pile's edges below it puts it back.

**Changing who is in a circle** (story 3):

- **The picker.** Edit in the lid opens the New circle sheet in its edit form. It is titled "Edit circle" and its name can be changed. Current members are ticked, there is Done for Create, and there is a New card tile at the start of the grid (story 3.1, D51). New card closes the picker and opens the editor with the circle filled in (story 4.1). The editor already writes the person, the date and the membership in one `saveCard` (spec 007).
- **Add to circle** is enabled in the hold menu and the opened card's actions (spec 006 FR-004). It lists the circles, the person's own ones ticked, and adding is the third tap (story 3.2); tapping a ticked one takes the person out, and New circle asks only for a name (D112). The list is an action sheet on iOS, because Flutter's system context menu has no submenus, and a simple dialog on Android ([M3 dialogs](https://m3.material.io/components/dialogs/guidelines)), from the hold menu and the opened card alike. A couple's card adds both people.
- **Deleting a circle** is in the circle card's hold menu (Edit circle, Delete circle, Delete last and red). Delete asks with the platform confirmation (`confirm`, D90) and then calls `deleteCircle`, which keeps the people and their cards (story 3.3).

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/ui/core/ui/deck/` (`deck.dart` from `coming_up/widgets/card_stack.dart`, with `stack_layout.dart`, `deck_physics.dart`, `riffle.dart` moved) | ui | The shared stack: paging, piles, riffle, screen reader actions, over any card; `CardStack` stays as Coming up's cards on it |
| `lib/ui/core/ui/circle_card.dart`, `circle_view.dart` | ui | The circle card (FR-001) and its facts |
| `lib/ui/core/ui/hold_menu.dart` | ui | The hold menu over any items, taken out of `card_actions.dart` for circle cards |
| `lib/ui/core/ui/face_folder.dart` | ui | Up to four spheres in a 2 × 2 tile, used by the circle card |
| `lib/ui/circles/view_models/circles_view_model.dart` | ui | The circles in order, each with its member count and first four faces |
| `lib/ui/circles/widgets/circles_stack.dart` | ui | The circles side of home: the deck of circle cards, or the intro card |
| `lib/ui/circles/view_models/circle_view_model.dart` | ui | One circle's people as person cards, ordered by next date |
| `lib/ui/circles/widgets/circle_screen.dart` | ui | Inside a circle: the lid (as a Hero) and the people's stack |
| `lib/ui/circles/widgets/circle_transition.dart` | ui | The circle's route: only the tint fades, 150ms under Reduce Motion, and the iOS edge swipe and Android predictive back, which a custom route doesn't get by itself |
| `lib/ui/core/ui/bar_buttons.dart`, `date_card.dart` | ui | `BarSymbolButton` for the lid's Back and `BarEditButton` for its Edit; the card's header inside a circle (the countdown, the name, a small face) |
| `lib/ui/circles/view_models/circle_sheet_view_model.dart` | ui | The name, the ticks, Create or Done |
| `lib/ui/circles/widgets/circle_sheet.dart` | ui | New circle and its edit form: name, suggested names, the people's grid, New card |
| `lib/ui/circles/widgets/add_to_circle.dart` | ui | Add to circle's list, used by Coming up and the opened card |
| `lib/ui/coming_up/widgets/bottom_bar.dart` | ui | + as a pull-down on the Circles side |
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | ui | Becomes the home screen's Coming up side; the segmented control cross-fades the two sides |
| `lib/ui/core/ui/segmented_switch.dart` | ui | Circles enabled |
| `lib/ui/core/ui/card_actions.dart` | ui | Add to circle enabled, with its submenu |
| `lib/data/repositories/circle/` | repositories | `updateCircle`, for the edit form |
| `lib/routing/routes.dart`, `router.dart` | routing | `/circles/:circleId`, `/circles/new` and `/circles/:circleId/edit` as sheets |
| `lib/ui/core/themes/app_spacing.dart`, `app_motion.dart` | ui | The stack's peek (D120), the 30ms stagger and its five-card cap, the 150ms cross-fade (D43) |
| `lib/l10n/app_en.arb` | ui | The screens' strings, "Circle · N people" as a plural |
| `test/ui/circles/...`, `test/ui/core/ui/circle_card_test.dart`, `test/data/repositories/circle/circle_repository_test.dart` | test | Stories 1 to 4, FR-001 to FR-003, `updateCircle` |

The data layer is already built (spec 003): `CircleRepository` has `watchCircles`, `watchMemberIds`, `createCircle`, `setMembers`, `addToCircle` and `deleteCircle`, and `circles.position` orders the stack. The edit form needs one more method, `updateCircle` (the name and the members in one write), which spec 003 FR-005 now lists. No schema change.

## Decisions

- **The pulled-out card is the opened card.** Story 2.2 says a tapped card "pulls out full size; tapping it again, swiping it down or tapping the pile puts it back". Everywhere else a tapped card opens as the opened card (spec 006), with its Edit, Add to circle, Share and Delete, and Call and Message on the day. A second, smaller pulled-out card would have no way to reach those, or would need a second set. So the pulled-out card is the opened card, springing from its place in the pile, as Wallet's pass comes up with its actions. Close or a swipe down puts it back. As built, the opened card covers the screen as it does everywhere else, so no pile edge shows to tap; the owner chose Close and swipe down only on 16 December 2026, and story 2.2 says so. A tap on the card's own face does not, because that face holds Call, Message and its notes, and a tap there must not close it. This changes story 2.2's "tapping it again"; the owner chose it on 16 December 2026, and story 2.2 says so.
- **New circle once a circle exists.** The spec says how the first circle is made (the intro card) but not later ones. On the Circles side, the bottom bar's + becomes a pull-down menu with New card and New circle, as Apple's Add pull-down buttons do ([HIG Pull-down buttons](https://developer.apple.com/design/human-interface-guidelines/pull-down-buttons)), which D51 already cites. On Android it is a Material menu from the same button ([M3 menus](https://m3.material.io/components/menus/guidelines)). On Coming up, + stays New card in one tap. Raised in this spec's pull request; the owner merged the plan with it on 16 December 2026.
- **Add to circle shows before any circle exists.** D49 says nothing outside Circles mentions circles until the first one exists. Spec 006 FR-004 keeps the hold menu's layout fixed, Add to circle included. Keeping the layout wins, because menu items that come and go are harder to learn, and HIG asks to keep a menu's items stable and dim the unavailable ones rather than remove them ([HIG Menus](https://developer.apple.com/design/human-interface-guidelines/menus)). With no circles, its submenu offers only New circle, which opens the New circle sheet with that person ticked. That is also the shortest way to a first circle from a card. Raised in this spec's pull request; the owner merged the plan with it on 16 December 2026.
- **A circle's colour is picked for you**, the colour fewest circles have, with `leastUsedColor` as a card's is (D52, spec 007 FR-003). It colours the circle card and the circle mark (D61). There is no colour choice in 010 (C1).
- **One card per person inside a circle**, their next date, ordered by next occurrence as Coming up is. An anniversary of two members shows once. The order the people were ticked in is not shown, as nothing in the app lets anyone arrange it.
- **A route and a Hero, not an in-place state.** The navigation model calls opening a circle a push with a platform pop. A route gives the iOS edge swipe, Android's predictive back and the screen reader's change of screen. Flutter's Hero flies the circle card into the lid ([Hero animations](https://docs.flutter.dev/ui/animations/hero-animations)), and with `transitionOnUserGestures` it follows the back swipe too. The route's own transition is a fade, so only the lid and the cards move.
- **The deck moves to `ui/core`**, because two features use it and one feature must not import another (`test/architecture_test.dart`). Coming up's tests move with it unchanged, as proof the move changes nothing.
- **The code lands in two pull requests**, one logical change each: first the Circles side (the deck shared, circle cards, intro, New circle, Add to circle, deleting; stories 1 and 3.2 to 3.3), then inside a circle (the lid, the people's stack, pulling out, the picker and New card; stories 2, 3.1 and 4).

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| Story 1.1 | `test/ui/circles/widgets/circles_stack_test.dart` | `'S1.1 no circles cross-fades to the intro card'`, `'D49 the intro is the only mention until a circle exists'` |
| Story 1.2 | `test/ui/circles/widgets/circle_sheet_test.dart` | `'S1.2 Family, three ticks and Create in four taps'` |
| Story 1.3 | same | `'S1.3 Create is dimmed without a name'`; also `'a new circle takes the colour fewest circles have'`, `'the people grid fits names at 200% text'` |
| Story 2.1 | `test/ui/circles/widgets/circle_screen_test.dart` | `'S2.1 the lid and the people as a stack, last open'` |
| Story 2.2 | same | `'S2.2 a card pulls out as the opened card and goes back'` |
| Story 2.3 | same | `'S2.3 Back and a tap on the lid gather them'`, `'S2.3 the iOS edge swipe gathers them'`, `'S2.3 a short iOS edge swipe stays'`, `"S2.3 Android's predictive back gathers them"`, `'S2.3 Android back gathers them'` |
| Story 2.4 | same | `'S2.4 an interrupted open reverses from where it is'` |
| Story 3.1 | `circle_sheet_test.dart` | `'Edit circle: renamed, members changed, Done'`, `'D51 New card in the edit form opens the editor in it'`; `'S3.1 + opens the picker with members ticked and New card'` |
| Story 3.2 | `test/ui/circles/widgets/add_to_circle_test.dart` | `'S3.2 Add to circle joins in three taps'`, `'D112 a ticked circle takes the person out when tapped'`, `'D112 New circle asks only for a name and stays put'`, `'D62 Add to circle in the opened card too'` |
| Story 3.3 | `circles_stack_test.dart` | `'S3.3 deleting a circle keeps its people and cards'` |
| Story 4.1 | `circle_screen_test.dart` | `'S4.1 New card from inside Family fills Family'`, `'a deleted circle closes its screen'` |
| FR-001 | `test/ui/core/ui/circle_card_test.dart` | `'FR-001 a folder of up to four faces, the group icon and the count'` |
| FR-002 | spec 012's import tests | (import is built there) |
| FR-003 | `circles_stack_test.dart` | `'FR-003 circles page and read as people do'`, `'each side keeps its place across the switch'`; Coming up's own tests run on the shared deck unchanged |
| D43 | `circle_screen_test.dart` | `'D43 Reduce Motion cross-fades in 150ms with no flight'` |
| New circle from + | `circles_stack_test.dart` | `'+ on Circles offers New card and New circle'` |

## Risks

- Moving the deck touches Coming up, the most used screen. The move is its own commit with Coming up's tests unchanged.
- A Hero during the iOS edge swipe and Android's predictive back is fiddly. If it doesn't track the finger well on a device, the fallback is the lid cross-fading, recorded here.
- The opened card from inside a circle must return to its pile slot, not to Coming up's stack. The detail already grows from its card through a `Hero` keyed by the occasion, and Heroes pair only between the two routes involved, so the pile's card is the one it returns to; a test proves it.
