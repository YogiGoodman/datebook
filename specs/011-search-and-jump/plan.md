# 011. Search and jump: plan

**Spec:** [spec.md](spec.md)

## Approach

Both ways of finding someone land on the same move: the Coming up stack goes to one card. Search finds a person. The month jump finds a month's first card. Neither changes the cards, the order or the database. They read the cards Coming up already holds.

**Search** (story 1):

- **Opening.** A pull down on the stack opens it (story 1.1, D72). So does a Search button in the bottom bar (FR-003). The pull is the quick way. The button is for anyone who can't or doesn't pull, and it is how people find search at all.
- **The search field** rises above the keyboard, the keyboard already up, as search in a bottom toolbar does on iOS 26 ([HIG Search fields: "Place search at the bottom if there's room"; a toolbar search "animates into a search field above the keyboard"](https://developer.apple.com/design/human-interface-guidelines/search-fields)). Its placeholder is "Search names". It has a close button (✕ on iOS, as Notes and Mail have beside their bottom search field). Before anything is typed, the stack stays where it is, dimmed behind.
- **Results** start with the first letter ("If possible, start search immediately when a person types", same page). They are a list in place of the stack, soonest first, one row per card: the small face, the name or the couple's names, and the countdown with the date ("In 4 days · 9 May"). A person with two dates has two rows, each labelled, as on their cards (D70).
- **Tapping a result** closes search and moves the stack to that card (story 1.2). Search and the keyboard go away together. The card is in front, so the next tap opens it.
- **No match** (story 1.3) is one line, "No one called ‘pri’", with Add a card under it. Add a card opens the editor with the typed text in Name, so the person doesn't type it twice.
- **Closing.** ✕, Android back, or the keyboard's Search key with nothing tapped close search and leave the stack where it was.

**Matching** (FR-001, FR-002):

- The index is built in memory from the same card list Coming up shows, with no new table, and rebuilt when the cards change. A card is found by any of its people's names. Labels and notes aren't searched; the spec asks for names.
- Each name and the query are folded the same way. The text is decomposed (Unicode NFD), so "é" becomes "e" plus an accent. The accents are dropped; vowel signs in scripts such as Devanagari are kept, because they are letters to their readers. It is lower-cased, and the Turkish dotless ı counts as i. So "pri" finds "Priya", "PRIYA" and "Prìya", and "zoe" finds "Zoë".
- A name matches when the folded query appears anywhere in it ("contains", story 1.2). So "lee" finds "Ann Lee" and "Kathleen".
- Dart has no Unicode normalisation of its own. The plan adds [unorm_dart](https://pub.dev/packages/unorm_dart) (MIT, pure Dart, Unicode 18) for NFD, with an entry in the decision log, rather than a hand-written table of accents that would miss scripts.

**The month jump** (story 2):

- **Opening.** Tapping the "3 of 48" counter opens it. The counter shows once the stack has more than seven cards (D72). With seven or fewer, the dots keep their tap for the previous or next card (D57), and there are too few cards to need a jump.
- **The months** are a grid of the next 12, from this month: three columns, four rows, each a tile with the month's name and how many dates fall in it ("3 dates"). A month with none is dimmed and can't be tapped (story 2.1). It is a sheet at half height with ✕ and the title "Jump to a month" on iOS ([HIG Sheets, medium detent](https://developer.apple.com/design/human-interface-guidelines/sheets)), and a Material modal bottom sheet on Android ([M3 bottom sheets](https://m3.material.io/components/bottom-sheets/guidelines)).
- **Tapping a month** closes the sheet and moves the stack to that month's first card (story 2.2). Coming up already finds that card for the digest notification (`FocusMonth`).
- The grid shows months, not days, so no first day of the week applies. Story 2.1's "where a calendar is shown" is met by showing none.

**Moving the stack.** A move of up to eight cards uses the stack's own spring (`moveDeck`). A longer one lands eight cards short at once and springs the last eight, so a jump to the 40th card takes the time of a short swipe ([v1 plan](../../docs/reference/v1-architecture-plan.md): "jumping uses jumpToPage, with the riffle limited to the last 8 cards"). With Reduce Motion it lands at once (D23, D43).

**Screen readers** (FR-003, WCAG 2.5.1):

- The Search button is labelled "Search", so no one needs the pull.
- The counter reads "Card 3 of 48, jump to a month" with a button trait.
- Results read as their card does ("Priya Shah, birthday, Thursday 12 August, in 223 days").

**Only on Coming up.** The spec names Coming up. On the Circles side, the Search button isn't shown and a pull does nothing. Finding a circle among a few needs no search (C1).

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/domain/search/fold.dart` | domain | `fold(text)`: NFD, accents dropped, lower case, ı as i (FR-002) |
| `lib/domain/search/name_index.dart` | domain | The index over cards: `search(query)` returns matching cards soonest first (FR-001) |
| `lib/ui/coming_up/view_models/search_view_model.dart` | ui | The query, the results, and the index built from Coming up's cards |
| `lib/ui/coming_up/widgets/search_overlay.dart` | ui | The field above the keyboard, the results list, no match with Add a card |
| `lib/ui/coming_up/widgets/pull_to_search.dart` | ui | The pull down on the stack: past 64pt it opens search, with one light haptic |
| `lib/ui/core/localization/card_words.dart`, `lib/ui/card_editor/view_models/card_editor_view_model.dart` | ui | A result's "In 4 days · 9 May" and the months' names; the editor starting with a name |
| `lib/ui/coming_up/widgets/month_jump_sheet.dart` | ui | The 12 months as a grid, dimmed when empty |
| `lib/ui/coming_up/widgets/bottom_bar.dart` | ui | The Search button on Coming up; the counter opens the month jump |
| `lib/ui/core/ui/page_dots.dart` | ui | The counter's tap and its label |
| `lib/ui/core/ui/deck/deck.dart` | ui | `moveDeck` springs at most eight cards |
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | ui | Search and the month jump wired to the stack |
| `lib/routing/routes.dart`, `router.dart` | routing | `Routes.newCard(name:)` for Add a card |
| `lib/ui/core/themes/app_spacing.dart`, `app_motion.dart` | ui | The pull threshold, the tile sizes, the eight-card limit |
| `lib/l10n/app_en.arb` | ui | "Search", "Search names", "No one called ‘{query}’", "Jump to a month", "{count} dates", the counter's label |
| `pubspec.yaml`, `docs/architecture/decisions.md` | — | `unorm_dart` and its entry (A25) |
| `test/architecture_test.dart` | test | `unorm_dart` allowed in the domain core, as `uuid` is |
| `test/domain/search/...`, `test/ui/coming_up/...` | test | Folding, the index, the screens |

## Decisions

- **A Search button as well as the pull.** FR-003 asks for a labelled button for screen reader users. WCAG 2.5.1 asks for a one-tap way to do anything a path gesture does, for everyone, not only screen reader users ([Understanding 2.5.1](https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures.html)). A pull is also hard to discover. So the button is visible: a magnifying glass in the bottom bar on Coming up, before + on the trailing side, as Mail and Notes put search in their bottom toolbars on iOS 26 (HIG Search fields). This amends D47's bottom bar (Settings, the dots, +) on the Coming up side. Raised in this plan's pull request; the owner merged the plan with it on 16 December 2026.
- **The same search on Android, with the field at the bottom.** Material's search view puts the field at the top ([M3 search](https://m3.material.io/components/search/guidelines)). Following the owner's direction that Android matches iOS's layout where it can, Android uses the same bottom field, in Material's search bar style: a full pill with a leading arrow that closes it. Nothing about Android stops the bottom field, and it keeps the field near the thumb as on iOS. Raised in this plan's pull request; the owner merged the plan with it on 16 December 2026.
- **Add a card brings the typed name.** Story 1.3 says "with Add a card". Carrying the query into Name saves typing it again. The editor's name field stays editable, and the person can clear it. Raised in this plan's pull request; the owner merged the plan with it on 16 December 2026.
- **A new package, unorm_dart.** Needed for FR-002 across scripts. Pure Dart, no platform code, no network. Recorded as A25 in the decision log with the code.
- **"Contains", not "starts with".** The story says contains. It also finds family names typed alone ("shah").
- **No recent searches.** HIG suggests showing them. Datebook keeps nothing it doesn't need, and with a hundred names a few letters already find anyone (C1).
- **The code lands in one pull request.** Search and the month jump share the stack move and the bottom bar, and neither is large.

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| FR-002 | `test/domain/search/fold_test.dart` | `'FR-002 case and accents fold away'`, `'FR-002 Turkish ı and İ fold to i'`, `'FR-002 scripts without case are kept'` |
| FR-001 | `test/domain/search/name_index_test.dart` | `'FR-001 contains, soonest first, either person of a couple'`, `'a person with two dates is found twice'` |
| Story 1.1 | `test/ui/coming_up/widgets/search_test.dart` | `'S1.1 a pull down opens search with the keyboard up'`, `'a short pull does nothing'` |
| Story 1.2 | same | `'S1.2 pri lists Priya soonest first and a tap moves the stack to her'` |
| Story 1.3 | same | `'S1.3 no match offers Add a card with the name typed'` |
| FR-003 | same | `'FR-003 the Search button opens search'`, `'Search is only on Coming up'` |
| Closing | same | `'✕ and back close search and leave the stack'` |
| Story 2.1 | `test/ui/coming_up/widgets/month_jump_test.dart` | `'S2.1 the counter opens 12 months, empty ones dimmed'`, `'with seven cards the dots keep their tap'` |
| Story 2.2 | same | `'S2.2 a month moves the stack to its first card'` |
| Moving | `test/ui/core/ui/deck/move_deck_test.dart` | `'a long move springs only the last eight cards'`, `'Reduce Motion jumps'` |
| iOS and Android | both screen tests | each runs on both platforms, as the editor's do |

## Risks

- A pull down on the stack must not fight the card's own vertical scroll at large text sizes (D73), the hold menu, or the horizontal swipe. The pull starts only when the card's content is at its top, as pull to refresh does, and only on a mostly vertical drag.
- The keyboard and the field must rise together without the stack jumping. The field sits in the screen's own inset, and the stack behind doesn't resize.
