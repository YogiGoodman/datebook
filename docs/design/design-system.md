# Design system

Every visual value in Datebook is a token, and every token traces to a decision in the [UX decision log](../reference/ux-decision-log.md#decision-log) (C7). This page is the index from decision to code: what each token is called in `lib/ui/core/themes/` and where its value comes from. When a value changes, it changes in the decision log first, then here, then in code, in one pull request.

The card looks the same on every platform. Everything the operating system owns (back navigation, scrolling physics, pickers, menus, sheets, notifications) behaves the way that platform does ([platform strategy](../reference/ux-decision-log.md#platform-strategy)).

## Colour

`AppColors` holds the page and ink colours. `CardPalette` holds the twelve card colour pairs, in hue order; a person's `color` field names one ([D06](../reference/ux-decision-log.md#decision-log); dark values from D88 and D91, all at HCT tone 30; coral, sand, lagoon, periwinkle and orchid from D125). The accent is the border of a birthday or anniversary card on the day itself: L* 45 in light and 75 in dark, at least 3:1 against the card ([D127](../reference/ux-decision-log.md#decision-log)). On the same days `CardSwatch.balloons` mixes the accent into the balloons' colours, and `AppDepth.balloonShine` and `balloonShade` light them; the pill and balloon sizes are in `AppSizes` and the balloons' spring, sway and stagger in `AppMotion` ([D131](../reference/ux-decision-log.md#decision-log)).

| Name | Light card | Light ink | Light accent | Dark card | Dark ink | Dark accent |
|---|---|---|---|---|---|---|
| `peach` | `#F7D0AE` | `#4A2310` | `#A1572F` | `#743411` | `#FBE3D2` | `#FAA478` |
| `coral` | `#FFC8BB` | `#501B14` | `#AD4D47` | `#73332F` | `#FFE4DE` | `#FF9F96` |
| `butter` | `#F3E1B3` | `#3E2C06` | `#85661A` | `#5B4300` | `#F8EDCB` | `#DBB365` |
| `sand` | `#ECDCCA` | `#3A2911` | `#8E621E` | `#534432` | `#F5E9DC` | `#E4AF68` |
| `sage` | `#CFE5CC` | `#1C3A1A` | `#2D793E` | `#24502C` | `#DDEFD9` | `#7ECA88` |
| `mint` | `#CBE6E3` | `#0F3532` | `#0B7772` | `#00504C` | `#D6F0EC` | `#0BCEC5` |
| `lagoon` | `#B8E2EE` | `#003342` | `#087588` | `#074E5B` | `#D9EFF5` | `#1CCAE9` |
| `sky` | `#C9DBF2` | `#16304F` | `#3C6AB4` | `#21467D` | `#DCE8F8` | `#9BB8FF` |
| `periwinkle` | `#D5D4F5` | `#24294E` | `#5A65B0` | `#3D4375` | `#EAE9FB` | `#AFB2FE` |
| `lilac` | `#E1D3F1` | `#30184F` | `#7B5CA5` | `#553782` | `#EAE0F7` | `#CDA9F9` |
| `orchid` | `#F3CEEB` | `#451D3F` | `#9A508E` | `#66355E` | `#FAE5F5` | `#EF9EE0` |
| `rose` | `#F4D3DE` | `#4A1528` | `#AD486C` | `#7E2648` | `#F9E0E8` | `#FF9BBA` |

Rules:

- Secondary text is ink at 75% alpha; with Increase Contrast it is full ink. Every pair passes WCAG AA in both themes; the measured ratios are in the [colour table](../reference/ux-decision-log.md#type-colour-themes-shape-and-depth) ([D04](../reference/ux-decision-log.md#decision-log), [D05](../reference/ux-decision-log.md#decision-log)).
- The app follows the system light or dark setting ([D07](../reference/ux-decision-log.md#decision-log)). The iOS dark background is pure black ([D08](../reference/ux-decision-log.md#decision-log)); Android uses Material's dark surface.
- The editor uses the platforms' form colours and three text levels ([D92](../reference/ux-decision-log.md#decision-log)): on iOS Apple's elevated grouped backgrounds and `label`, `secondaryLabel` and `placeholderText`, resolved from `CupertinoColors` so they follow light, dark and Increase Contrast; on Android the same structure in Material's nearest neutral tones: sheet `formSheetLight` `#EEEEEE` and `formSheetDark` `#1F1F1F`, groups `formGroupLight` white and `formGroupDark` `#2A2A2A`, second text level `#474747` and `#C6C6C6`, dividers `#C6C6C6` and `#474747`.
- No wallpaper-based dynamic colour ([D09](../reference/ux-decision-log.md#decision-log)).
- The page uses the neutral `#FBFAF7` in light and `#1C1C1E` in dark on Android (`AppColors.pageLight`, `pageDark`), the same neutral as the closing card ([D64](../reference/ux-decision-log.md#decision-log)); text on the page is the opposite neutral (`inkOnPageLight`, `inkOnPageDark`). Derived from D64.
- On Android a switch's off track uses `fieldLight` `#E2E2E2` and `fieldDark` `#353535`, Material's neutral tone 90 and tone 22 for `surfaceContainerHighest`, so they stand apart from the page ([D89](../reference/ux-decision-log.md#decision-log); [material-color-utilities](https://github.com/material-foundation/material-color-utilities/blob/main/typescript/dynamiccolor/color_spec_2021.ts)).
- Colour never carries meaning alone: a circle mark is a dot plus the circle's name ([D61](../reference/ux-decision-log.md#decision-log)).

## Type

`AppTypography` uses the system font (SF Pro on Apple, Roboto on Android; [D01](../reference/ux-decision-log.md#decision-log)). Sizes are logical points and scale with the person's text setting up to 200% ([D03](../reference/ux-decision-log.md#decision-log)).

| Token | Size | Weight | Used for |
|---|---|---|---|
| `cardName` | 40 | Bold, tight tracking | The name on a card; wraps to two lines |
| `cardMeaning` | 22 | Bold | "Turns 60" |
| `cardDetail` | 15 | Semibold or regular | Countdown and detail line |
| `dateTileDay` | 30 | Bold | Day number in the date tile |
| `dateTileMonth` | 12 | Bold, uppercase, +12% tracking | Month in the date tile; the smallest text ([D02](../reference/ux-decision-log.md#decision-log)) |
| `screenTitle` | 28 | Bold | Screen titles |
| `body` | 17 | Regular | Plain screens such as settings; Apple's default text size ([typography](../reference/ux-decision-log.md#type-colour-themes-shape-and-depth)) |

"Tight tracking" on `cardName` is −2% of the size (−0.8); the date tile month's +12% is 1.44. Both derived from the log's wording.

On iOS every other style uses Apple's SF Pro tracking for its size, from `AppTypography.appleTracking` (17pt −0.43, 15pt −0.23, 12pt 0), so widgets read the styles through `AppText.of(context)`, which the theme builds for its platform, in place of Material's added letter spacing; Android keeps Material's ([D93](../reference/ux-decision-log.md#decision-log)).

## Space, size and shape

| Token group | Values | Source |
|---|---|---|
| `AppSpacing` | 8-point grid with 4-point half steps: `xs` 4, `s` 8, `m` 16, `l` 24, `xl` 32 | [D18](../reference/ux-decision-log.md#decision-log) |
| `AppSizes.minTarget` | 48 × 48 with 8 between targets | [D17](../reference/ux-decision-log.md#decision-log) |
| `AppRadii` | `card` 32, `tile` 16, `sheet` 24 (top corners), controls fully round | [D10](../reference/ux-decision-log.md#decision-log) |
| `AppShadows.card` | One shadow, 24 blur, 12% opacity | [D12](../reference/ux-decision-log.md#decision-log) |
| `AppSizes.cardMaxWidth` | 430 | [D73](../reference/ux-decision-log.md#decision-log), [D74](../reference/ux-decision-log.md#decision-log) |
| `AppSizes.cardMargin` | 28 each side on compact windows | [D73](../reference/ux-decision-log.md#decision-log) |
| `AppSizes.sphere` | 196 on phones, shrinking at large text sizes | [The card](../reference/ux-decision-log.md#the-card) |
| `AppSizes.animalFace`, `animalTile` | 72 for each face in the animal sheet, in columns at most 96 wide | [D132](../reference/ux-decision-log.md#decision-log) |

Window size classes come from one helper using `AppBreakpoints`: compact under 600, medium 600 to 840, expanded 840 and above ([D15](../reference/ux-decision-log.md#decision-log)).

## Motion

`AppMotion` holds every duration, curve and spring. Gestures use springs; the app's own movements use Material easing; Reduce Motion turns both into 150ms cross-fades ([D19](../reference/ux-decision-log.md#decision-log) to [D23](../reference/ux-decision-log.md#decision-log)).

| Token | Value | Used for |
|---|---|---|
| `settle` | Spring, 0.35s, bounce 0.1 | Next card settling after a swipe |
| `returnToRest` | Spring, 0.30s, bounce 0 | Card returning after a cancelled swipe |
| `expand` | Spring, 0.45s, bounce 0 | Card opening into its detail |
| `enter` | `Easing.emphasizedDecelerate` | Sheets and banners appearing |
| `exit` | `Easing.emphasizedAccelerate` | Sheets and banners leaving |
| `press` | `Durations.short2` (100ms) | Press scale to 0.98 ([D24](../reference/ux-decision-log.md#decision-log)) |
| `fade` | `Durations.short3` (150ms) | Reduce Motion cross-fades |
| `tint` | `Durations.short4` (200ms) | Background tint following the front card |
| `riffle` | Under 0.45s total, 160ms per card, 55ms apart | Back to today ([D65](../reference/ux-decision-log.md#decision-log)) |

Springs are built with `SpringDescription.withDurationAndBounce`, so the numbers match the log directly.

## Haptics

`AppHaptics` exposes four moments and nothing else ([D29](../reference/ux-decision-log.md#decision-log), [D76](../reference/ux-decision-log.md#decision-log)): swipe threshold, card saved, selection ticked, riffle landed. Presses, scrolling and screen changes get none.

## Components

Shared components live in `lib/ui/core/ui/`. Each card and control has a golden test in light, dark and at 200% text; the parts inside them are covered by those goldens.

| Component | What it is | Decisions | Since |
|---|---|---|---|
| `DateCard` | The person card: header, sphere, name, footer, and on-the-day actions | [The card](../reference/ux-decision-log.md#the-card), D24, D61, D70, D101 | 005, 010 |
| `CardSurface` | The shape every card shares: fill, radius, one shadow, pressed and focused states | D24 | 005 |
| `FaceSphere` | Photo, or initials on a two-tone fill of the card's hue; photos since 007 | D05, D82 | 005 |
| `DateTile` | Month over day | D02 | 005 |
| `CircleMarkLabel` | A capsule with the circle's dot and name, so colour is never the only cue; on Coming up a tap opens the circle, asking which when there are more | D61, D109 | 005, 010 |
| `ClosingCard` | After the last card: "That's everyone for the next 12 months" and Back to today on Coming up; "That's all your circles", Back to the first circle and New circle on Circles | D63, D64, D108 | 005, 010 |
| `EmptyCard` | One label, one line, one primary and at most one secondary action; Coming up's is the welcome | D48 | 005, 008 |
| `PageDots` | Dots, or "3 of 48" past seven cards; tapping either side of the active dot, or of the counter's middle, moves one card | D28, D57, D72, D102 | 005, 011 |
| `SegmentedSwitch` | Coming up \| Circles; Cupertino on iOS in the system's own colours (a white thumb with a shadow, grey in dark), Material on Android; the two sides cross-fade and each keeps its place | D59, D105 | 005, 010 |
| `Deck` | The dealt stack, its piles, riffle and screen reader actions, over any card: Coming up's people (`CardStack`, ending on the closing card) and the circles | D54 to D58 | 005, 010 |
| `CardHero` | The card growing into its detail and back: a straight flight on the expand spring | D20, D23 | 006 |
| `HoldMenu`, `CardActionsMenu` | The hold menu: system context menu on iOS, a Material menu at the finger elsewhere; Delete last and red. `HoldMenu` takes any items, so circle cards use it too (Edit circle, Delete circle) | D62 | 006, 010 |
| `CardActionsRow` | Add to circle, Share and Delete at the bottom of the opened card; Edit sits at its top right, Close at its top left (✕ on iOS), both on a container | D62, D94, D96, D97 | 006 |
| `confirm` | The platform confirmation, red when destructive: an action sheet on iOS, a dialog on Android; used by Delete and Discard | D62, D90 | 007 |
| `ChoiceField`, `MultiChoiceField`, `FieldGroup`, `SwitchRow`, `NavRow`, `ActionRow`, `InfoRow`, `GroupHeader`, `GroupFooter`, `DestructiveRow`, `FormColors`, `formDecoration` | The editor's form: grouped rows on both platforms (an inset grouped list on iOS, a rounded Material container on Android), each choice a row whose value opens the system menu, rows with a leading platform icon, switch rows, a centred red Delete row with no icon, and the form's surfaces and text levels; on iOS fields show placeholders, on Android floating labels; every row of the first group, text fields included, leads with an icon, and rows are at least 52pt on iOS. Settings adds rows with a trailing value (a chevron on iOS when they open something, drawn disabled until their screen exists), an action row in the tint colour, a state row with a line under its title, a switch row with a line, and a footer under a group; titles and lines wrap at large text sizes; Material switches click as a selection, and `dismissKeyboard` closes the keyboard on a tap outside a field | D89, D92, D95, D97, D99 | 007, 009 |
| `sheetPage`, `showWheelPopup` | The sheet that rises from the bottom (fades with Reduce Motion), used by the editor and Settings; iOS's wheels in a bottom popup with Done, used by the date and time pickers | D23, D30 | 007, 009 |
| `CircleCard`, `FaceFolder` | The circle card: the group icon and "Circle · N people", the faces in a folder tile sized by count (one, two overlapping, three in a triangle, four in a grid) where a person card has its sphere, the name, and the circle's next date; with no one, a dashed folder, "No one in this circle yet" and Add people | D60, D107 | 010 |
| `CircleHero`, `Lid` | Inside a circle: the circle card flying into the lid and back, and the lid itself (Back, the name and count, Edit); a tap on the lid goes back | D101 | 010 |
| `BarSymbolButton`, `BackGestures` | A bar button that is a platform symbol on a 44pt container (Close, Back, Add people), and the iOS edge swipe and Android predictive back for routes that draw their own transition | D96, D97, D101 | 006, 010 |
| `SearchOverlay`, `PullToSearch` | Search over Coming up: the pull that opens it, the field above the keyboard (a search field with ✕ on iOS, a Material search bar on Android), the results as list rows with a small face, and no match as "No results for …" with a hint and Add a card for "…" as a tinted or tonal button | D102, D104 | 011 |
| `AllDatesView`, `AllDatesList` | All dates, in place of Coming up's cards while the bar's toggle is on: each month's name as a large heading with its number of dates, over its cards as a `DateStack` | D115, D119, D121 | 016 |
| `DateStack` | Date cards each over the one before, one open whole and the rest showing face, name, line and countdown; a tap swaps the open card in one spring. All dates and a circle's people use it | D119, D120 | 016, 010 |
| `chooseImportSource` | Import's sources: an action sheet on iOS, a modal bottom sheet on Android, with a line saying which files Datebook reads; today only Import a file | D103 | 012 |
| `ImportSheet` | The import preview: ✕, the source, Select all or none, the cards two to a row, left-out entries counted, a one-line message with Done for an unreadable, newer or empty file, and a bottom bar with the count and Add | D103 | 012 |
| `PreviewTile` | A mini card in the preview: the card's colour, face, names, what it is, the date, an optional note, and a tick in the corner; reads as one checked or unchecked button | D103 | 012 |

The card editor's own parts (`KindField`, `SecondPersonField`, `ColorSwatches`, `CircleField`, the date picker, the photo's action sheet (D86) and the notifications sheet) live in `lib/ui/card_editor/widgets/`, as only the editor uses them.

`cardRect`, `behindCountFor` and `windowClassOf` in `card_size.dart` place the front card for every window size (D15, D73, D74).
