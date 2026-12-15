# 008. Welcome: plan

**Spec:** [spec.md](spec.md)

## Approach

The welcome is not a new screen. It is Coming up's empty card from spec 005, given the welcome's words (FR-001): with no cards, the stack shows one `EmptyCard` reading "Keep the dates that matter", then "Add a birthday, an anniversary or a day to remember.", with Start with an empty card and Import from Contacts. Whether it shows depends only on the card count, which `ComingUpViewModel` already provides. Nothing is stored as "seen" (FR-002). Start with an empty card opens the editor at `/card/new` (story 1.2), as Add a card does now.

The launch screen on both platforms becomes a plain background in Coming up's own page colour, so the welcome or the first card appears with no flash (D36, story 1.1). On iOS, `LaunchScreen.storyboard`'s view takes a named colour, `LaunchBackground`, from `Assets.xcassets`: #FBFAF7 in light and #000000 in dark (`AppColors.pageLight`, `pageDarkIOS`). On Android, `launch_background.xml` draws `@color/launch_background`: #FBFAF7, and #1C1C1E under `values-night` (`pageDark`). From Android 12 the system splash screen replaces it, so `values-v31` and `values-night-v31` set `windowSplashScreenBackground` to the same colour. `windowSplashScreenAnimatedIcon` gets a transparent drawable, so the splash is as plain as iOS's until spec 015 brings the app icon.

Nothing asks for a permission at launch (story 1.3, D32). Today that is already true: notifications are asked for only after the first card is saved (spec 007 story 4). A test pins it.

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/ui/coming_up/widgets/coming_up_screen.dart` | ui | The empty card's words and actions |
| `lib/l10n/app_en.arb` | ui | `welcomeTitle`, `startEmptyCard` |
| `ios/Runner/Base.lproj/LaunchScreen.storyboard` | platform | The view's background from the named colour |
| `ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json` | platform | Light and dark launch colours; Flutter's empty `LaunchImage` goes |
| `android/app/src/main/res/drawable/launch_background.xml`, `drawable-v21/launch_background.xml` | platform | The plain background |
| `android/app/src/main/res/values/colors.xml`, `values-night/colors.xml` | platform | `launch_background` |
| `android/app/src/main/res/values/styles.xml`, `values-night/styles.xml` | platform | `NormalTheme`, shown until Flutter's first frame, in the same colour |
| `android/app/src/main/res/values-v31/styles.xml`, `values-night-v31/styles.xml` | platform | Android 12 splash background and no icon |
| `android/app/src/main/res/drawable/splash_icon_none.xml` | platform | A transparent splash icon |
| `test/platform/launch_screen_test.dart` | test | The launch colours match `AppColors` |

## Decisions

- **Before spec 012, Start with an empty card is the primary action.** Journey 1 makes Import from Contacts primary, but importing arrives with spec 012. Until then, Import from Contacts shows as the secondary action, drawn disabled, as actions without screens are in spec 006 (FR-004). Spec 012 makes it primary and enabled. [Raised with the owner in this spec's pull request.]
- **The welcome replaces spec 005's empty-card words** ("No dates yet"). FR-001 says the welcome is that empty card, so there is one empty state, not two. Spec 005's text is updated in the same change.
- **No icon on the Android 12 splash for now.** The system shows the app icon by default. Datebook's icon doesn't exist yet (spec 015), and Flutter's placeholder would be the first thing people see, so the splash stays plain. Spec 015 revisits it.

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| Story 1.1, FR-001 | `test/ui/coming_up/widgets/coming_up_screen_test.dart` | `'008 S1.1 no cards shows the welcome card'` |
| Story 1.2 | same | `'008 S1.2 Start with an empty card opens the editor'` |
| Story 1.3 | same | `'008 S1.3 nothing asks for a permission at launch'` |
| FR-001 | same | `'008 FR-001 the welcome returns when the last card is deleted'` |
| FR-002 | same | `'008 FR-002 nothing about the welcome is stored'` |
| Story 1.1 (launch) | `test/platform/launch_screen_test.dart` | `'the launch colours match the first screen'` |
| Goldens | `test/goldens/cards_golden_test.dart` | the empty card in light, dark and 200% text |

## Risks

- The launch screen can't be seen in a widget test. The colour test reads the files; the device checklist covers the look on both phones, including Android 12's splash.
- iOS caches launch screens. After the change, delete the app before the device check (already in the device checklist).
