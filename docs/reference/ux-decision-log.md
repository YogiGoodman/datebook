# Datebook — UX principles and design decision log

> **Reference document.** Written before the build, while the app was called Keepsake, and kept as the source the specs cite. Where it disagrees with `docs/constitution.md`, `docs/architecture/` or an accepted spec, those win. Change it only to fix a fact, in its own commit.

Dec 7, 2026 · @Yogi

## Principles

Every design choice in Datebook traces back to a published Apple, Google, Flutter or W3C guide. Where no guide sets a value, the decision log marks it **Derived** and names the rule it must satisfy.

**How sources rank when they disagree**

1. Platform requirements: what iOS and Android enforce (edge-to-edge, permissions, back gestures).
2. [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines) on iPhone, iPad and Mac; Material 3 and Android design guidance on Android.
3. [WCAG 2.2](https://www.w3.org/WAI/standards-guidelines/wcag/new-in-22/) level AA for contrast, target size and gestures.
4. [Flutter documentation](https://docs.flutter.dev/ui/accessibility/ui-design-and-styling) for how to build each choice.

Nothing is copied from other apps or open-source code. Platform behaviours (back navigation, scrolling, haptics, notifications, pickers) follow each platform's own rules. The cards, colours and type stay identical everywhere.

**The six rules**

1. **One thing per screen.** One card, one circle or one task at a time. No lists, tabs or dashboards.
2. **Content first, controls last.** The card is content, so it carries no glass, no gloss and no buttons except on the day itself.
3. **Quiet by default.** At most one notification a month, and haptics only at moments of commitment.
4. **Accessible by default.** WCAG AA contrast, 200% text size, screen readers, reduced motion and a non-swipe alternative for every swipe.
5. **Familiar gestures mean familiar things.** Swipe moves through cards, tap opens one, long-press shows options. System edge gestures always win.
6. **Every value is a token, and every token is logged.** No value appears in code unless it is in the decision log.

## Platform strategy

The card is Datebook's own design and looks the same everywhere. Everything the operating system owns behaves the way that platform's users expect.

**Android follows the iOS design wherever Android has a native way to do it** (the owner's direction, 15 December 2026). Layout, grouping, text levels and the order of things match iOS. Only where Android has no native equivalent, or Google's guidelines recommend a different pattern, does Android use its own, and that is listed in the table below. Nothing is forced: Datebook never imitates an iOS control on Android. Since Material 3 Expressive (Android 16 QPR1), Google's own apps, Settings, Phone and Contacts among them, put list rows in rounded containers ([9to5Google](https://9to5google.com/2025/09/08/google-material-3-expressive-redesign/), [Compose `SegmentedListItem`](https://developer.android.com/reference/kotlin/androidx/compose/material3/SegmentedListItem.composable)), so grouped rows are native on both.

| Area | iPhone, iPad, Mac | Android | Source |
| --- | --- | --- | --- |
| Cards, colours, layout, motion | Identical | Identical | Datebook design system |
| Typeface | System font (SF Pro) | System font (Roboto) | [Apple: system fonts support Dynamic Type and Bold Text automatically](https://developer-mdn.apple.com/design/human-interface-guidelines/foundations/typography) |
| Back navigation | Edge swipe from the left | System back and predictive back | [Flutter platform adaptations](https://docs.flutter.dev/platform-integration/platform-adaptations) |
| Scrolling (card back, settings) | Bouncing physics | Clamping physics | [Flutter BouncingScrollPhysics](https://api.flutter.dev/flutter/widgets/BouncingScrollPhysics-class.html) |
| Forms (the editor) | Inset grouped rows | The same grouped rows in Material containers; choices open a Material menu | [HIG Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables), Material 3 Expressive lists (above) |
| Confirming Delete and Discard | Action sheet | Dialog (Android has no action sheet; Material recommends a dialog) | [Material 3 dialogs](https://m3.material.io/components/dialogs/guidelines) |
| Date entry | iOS wheel picker | Material date picker; without a year, Month and Day wheels (D99) | [Apple: pickers for dates](https://developer.apple.com/design/human-interface-guidelines/selection-and-input.md) |
| Haptics | System feedback generators | HapticFeedbackConstants | [Android haptics principles](https://developer.android.com/develop/ui/views/haptics/haptics-principles) |
| Notifications | Active interruption level | One channel, default importance | [Apple: managing notifications](https://developer-rno.apple.com/design/human-interface-guidelines/patterns/managing-notifications) |
| Floating controls | Plain translucent fill, no imitation glass | Same | [Apple: Liquid Glass is for controls, not content](https://developer.apple.com/design/human-interface-guidelines/materials.md) |

On floating controls: Flutter's own docs still list Liquid Glass support as an [open issue](https://docs.flutter.dev/platform-integration/ios/ios-latest.html). Datebook therefore uses an honest translucent fill rather than a fake glass effect, and revisits this when Flutter supports the real material.

The app shows the system font on the device. The Inter font in the design mockups is a stand-in for it.

## Layout

The card stack is sized from the window the app actually has, never from the device model. It always sits inside the safe area.

- **Safe areas first.** Apple asks apps to respect system safe areas and margins so content avoids the Dynamic Island, the rounded corners and the Home indicator ([Layout](https://developer-rno.apple.com/design/human-interface-guidelines/foundations/layout)). On Android, an app targeting SDK 35 is drawn [edge-to-edge on Android 15 and later](https://developer.android.com/training/system-ui/status). Datebook draws its background behind the system bars and insets every card and control by the system padding.
- **Size classes, not device checks.** Android's breakpoints are compact under 600dp, medium from 600 to 840dp, and expanded above 840dp ([window size classes](https://developer.android.com/develop/adaptive-apps/guides/use-window-size-classes)). Google is explicit that size classes are [not meant for is-tablet logic](https://developer.android.google.cn/develop/ui/compose/layouts/adaptive/use-window-size-classes?hl=el). Apple gives the same advice for iPhone Duo: [use size classes and avoid fixed widths](https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo.md).

| Window | Card width | Card height | Stack |
| --- | --- | --- | --- |
| Compact width (phones) | Window width minus 28pt margins (D73) | Fills the space between the segmented control and the bottom bar (D73) | 2 cards visible behind |
| Medium or expanded (iPad, foldables, Mac) | At most 430pt, centred (D74) | Same as compact | 2 cards visible behind |
| Compact height (phone in landscape, under 480dp) | Same | Sphere and name move left, date moves right | 1 card visible behind |

- **Orientation.** iPhone runs portrait only. iPad, Mac and large Android screens support every orientation and multitasking size.
- **Spacing.** An 8-point grid with 4-point half steps (Derived). All controls are at least 48 × 48, which satisfies [Apple's 44 × 44 pt minimum](https://developer.apple.com/design/tips) and [Android's 48 × 48dp with 8dp gaps](https://support.google.com/accessibility/android/answer/7101858) at once.
- **Never clip.** At the largest text sizes the name wraps to two lines and the sphere shrinks to keep the footer visible. Nothing else is cut off. The one exception is a name too long for the card even beside the smallest sphere: on the card only, its last line ends in an ellipsis, and the full name stays in the detail, the editor and for screen readers. A word breaks inside itself only when it doesn't fit even at 75% of its size (D87).

## Type, colour, themes, shape and depth

The card uses the system font, seven tested colour pairs, one radius family and no gloss. Every text pair passes WCAG AA in both light and dark mode, measured below.

**Type**

Apple's default text size on iPhone is 17pt and its minimum is 11pt ([Typography](https://developer.apple.com/design/human-interface-guidelines/typography.md)). Datebook's smallest text is 12pt. All sizes scale with the user's text setting up to 200%, the level [Apple's accessibility guidance](https://unpkg.com/apple-hig-mcp@1.1.3/content/accessibility.md) aims for. Android 14 scales large text [nonlinearly up to 200%](https://docs.flutter.dev/release/breaking-changes/android-14-nonlinear-text-scaling-migration.html), so Datebook uses Flutter's TextScaler rather than a single scale factor.

| Role | Size (pt / sp) | Weight | Notes |
| --- | --- | --- | --- |
| Name on card | 40 | Bold, tight tracking | Wraps between words; past two lines the sphere shrinks to make room (D87) |
| Meaning ("Turns 60") | 22 | Bold |  |
| Countdown, detail line | 15 | Semibold / regular |  |
| Date tile day | 30 | Bold |  |
| Date tile month | 12 | Bold, uppercase, +12% tracking | Smallest text in the app |
| Screen titles | 28 | Bold |  |

**Colour**

Text contrast must be at least [4.5:1, or 3:1 for large text and meaningful non-text elements](https://w3.org/WAI/WCAG22/Understanding/non-text-contrast). Secondary text is the ink colour at 75% opacity. The ratios below were computed with the WCAG formula.

| Card colour | Light card / ink | Ink | Ink 75% | White initials on sphere | Dark card / ink | Ink | Ink 75% |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Peach | #F7D0AE / #4A2310 | 9.5:1 | 5.0:1 | 4.3:1 | #743411 / #FBE3D2 | 7.6:1 | 5.0:1 |
| Coral | #FFC8BB / #501B14 | 9.4:1 | 5.1:1 | 4.5:1 | #73332F / #FFE4DE | 7.8:1 | 5.1:1 |
| Butter | #F3E1B3 / #3E2C06 | 10.4:1 | 5.2:1 | 4.0:1 | #5B4300 / #F8EDCB | 8.0:1 | 5.3:1 |
| Sand | #ECDCCA / #3A2911 | 10.4:1 | 5.3:1 | 4.2:1 | #534432 / #F5E9DC | 7.8:1 | 5.2:1 |
| Sage | #CFE5CC / #1C3A1A | 9.4:1 | 4.9:1 | 3.9:1 | #24502C / #DDEFD9 | 7.7:1 | 5.1:1 |
| Mint | #CBE6E3 / #0F3532 | 10.1:1 | 5.2:1 | 4.0:1 | #00504C / #D6F0EC | 7.8:1 | 5.1:1 |
| Lagoon | #B8E2EE / #003342 | 9.8:1 | 5.1:1 | 4.2:1 | #074E5B / #D9EFF5 | 7.8:1 | 5.2:1 |
| Sky | #C9DBF2 / #16304F | 9.5:1 | 5.0:1 | 4.2:1 | #21467D / #DCE8F8 | 7.6:1 | 5.1:1 |
| Periwinkle | #D5D4F5 / #24294E | 9.7:1 | 5.1:1 | 4.4:1 | #3D4375 / #EAE9FB | 7.8:1 | 5.2:1 |
| Lilac | #E1D3F1 / #30184F | 10.8:1 | 5.6:1 | 4.6:1 | #553782 / #EAE0F7 | 7.3:1 | 4.9:1 |
| Orchid | #F3CEEB / #451D3F | 9.9:1 | 5.2:1 | 4.4:1 | #66355E / #FAE5F5 | 7.9:1 | 5.2:1 |
| Rose | #F4D3DE / #4A1528 | 10.6:1 | 5.6:1 | 4.5:1 | #7E2648 / #F9E0E8 | 7.5:1 | 4.9:1 |

Initials are 76pt, so the large-text minimum of 3:1 applies. White initials are measured against the sphere's lighter end, the card colour 55% of the way to its ink (`AppDepth.sphereLightStart`); the lowest result is 3.9:1. Coral, Sand, Lagoon, Periwinkle and Orchid were added on 17 December 2026 (D125).

**Themes**

- Datebook follows the system light or dark setting. Apple asks that every colour [work in light, dark and increased-contrast contexts](https://developer.apple.com/design/human-interface-guidelines/color.md), and its Dark Mode palette uses [dimmer backgrounds and brighter foregrounds](https://developer-mdn.apple.com/design/human-interface-guidelines/foundations/dark-mode).
- Dark mode background: pure black on iOS, matching Apple's [system background in Dark Mode](https://developer.apple.com/videos/play/wwdc2019/808/), and Material's dark surface on Android (Derived).
- With Increase Contrast on, secondary text becomes full-strength ink.
- No dynamic (wallpaper) colour. Each person's card colour is their identity. Android's own guidance warns to [avoid mixing too many colour sources within the same view](https://developer.android.com/design/ui/mobile/guides/styles/color).

**Shape**

One radius family (Derived): card 32, date tile 16, sheets 24 at the top corners, and circles or capsules for every control. No guide fixes a radius for a full-screen card, so these values are chosen and then logged.

**Depth and gloss**

- Cards are content, and Apple says [don't use Liquid Glass in the content layer](https://developer.apple.com/design/human-interface-guidelines/materials.md). Cards are solid fills with no glass, glare or specular highlight.
- Each card has one soft shadow, 24 blur at 12% opacity (Derived). The cards behind are separated by tone and position rather than heavier shadow, in line with Material's [tone-based surfaces](https://material.io/blog/tone-based-surface-color-m3).
- The sphere gets a two-tone shading of its own hue so it reads as round. It has no highlight spot and no reflection.

## The card

The card has five parts and eight states. Every state change gives visible feedback, and only commitments get a haptic.

**Anatomy, top to bottom**

1. **Header row:** countdown on the left ("In 3 days"), circle or relation on the right ("Family").
2. **Sphere:** the photo, or initials on a two-tone fill of the card's hue. It is 196pt on phones and shrinks at large text sizes.
3. **Name:** centred; two lines beside the full sphere, more as the sphere shrinks to make room (D87).
4. **Footer:** the date tile (month over day) beside the meaning ("Turns 60") and the detail ("Birthday · Thursday").
5. **On the day only:** Call and Message buttons replace the footer detail.

**States**

Material defines a pressed state as communicating a tap and a dragged state as press-and-move, and requires every state to be [clearly distinguishable](https://m2.material.io/go/design-states).

| State | Trigger | What changes | Motion | Haptic |
| --- | --- | --- | --- | --- |
| Rest | — | Scale 1.0, base shadow | — | — |
| Pressed | Finger down, not yet moving | Scale 0.98, fill 8% darker | 100ms, standard decelerate | None |
| Dragging | Moves past the system touch slop | The front card follows the finger 1:1 sideways, no tilt; the next card rises out of the stack behind it | Tracks the finger directly | None |
| Threshold crossed | Drag passes half a page | Next card's colour starts to show in the background | Live | Light impact (D29); the page dots move |
| Released, commit | Past half a page, or a fling | The card settles on the left pile and the next one reaches the front; at the first or last card it stretches and springs back instead | Spring 0.35s, bounce 0.1, continuing the release speed | None (already given) |
| Released, cancel | Below threshold | Card returns to rest | Spring 0.30s, bounce 0 | None |
| Opened | Tap | Card expands into its detail view (notes, gift ideas, edit) | Spring 0.45s, bounce 0 | None |
| Options | Long press (system duration) | System context menu: Edit, Add to circle, Share, Delete (all also in the opened card) | System | System |
| Focused | Keyboard, Switch Control or TalkBack focus, never after a touch (Flutter's traditional highlight mode, as Material's own focus highlights) | 3pt ring in the ink colour, 4pt outside the card | 100ms fade | None |

A long press is the platform pattern for [revealing additional controls](https://developer-rno.apple.com/design/human-interface-guidelines/inputs/touchscreen-gestures). Using tap to open and swipe to move keeps to Apple's rule that [familiar gestures shouldn't trigger unique actions](https://developer.apple.com/design/human-interface-guidelines/gestures.md).

**A non-swipe way to do everything**

WCAG requires that anything done with a path-based gesture such as a swipe [can also be done with a single pointer](https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures).

- The page dots are one 48pt-tall control. Tapping left of the active dot goes back a card; tapping right goes forward.
- Screen readers get one element per card, labelled "Mum, turns 60, Thursday 10 December, in 3 days, Family", with custom actions Next card, Previous card and Open.

## Motion and haptics

Anything a finger moves uses a spring. Anything the app moves on its own uses Material's easing and duration tokens. With Reduce Motion on, both become short cross-fades.

**Why springs for gestures.** Apple's motion team explains that springs are the only animation type that keeps [continuity when a gesture ends with velocity](https://developer.apple.com/videos/play/wwdc2023/10158/?time=900); an ease curve jerks to a halt instead. Apple describes springs with just [two parameters, duration and bounce](https://apple.co/42paGvd), and Flutter offers the same model through [SpringDescription.withDurationAndBounce](https://api.flutter.dev/flutter/physics/SpringDescription/SpringDescription.withDurationAndBounce.html), so iOS and Android share one definition.

| Token | Value | Used for | Source |
| --- | --- | --- | --- |
| spring.settle | 0.35s, bounce 0.1 | Next card settling after a swipe | Apple spring model |
| spring.return | 0.30s, bounce 0 | Card returning after a cancelled swipe | Apple: non-bouncy springs |
| spring.expand | 0.45s, bounce 0 | Card opening into its detail view | Apple spring model |
| ease.enter | Cubic(0.05, 0.7, 0.1, 1.0) | Sheets and banners appearing | [Material emphasized decelerate](https://api.flutter.dev/flutter/material/Easing/emphasizedDecelerate-constant.html) |
| ease.exit | Cubic(0.3, 0.0, 0.8, 0.15) | Sheets and banners leaving | [Material emphasized accelerate](https://api.flutter.dev/flutter/material/Easing/emphasizedAccelerate-constant.html) |
| dur.press | 100ms | Press scale-down | [Material short2](https://api.flutter.dev/flutter/material/Durations/short2-constant.html) |
| dur.fade | 150ms | Reduce Motion cross-fades | [Material short3](https://api.flutter.dev/flutter/material/Durations/short3-constant.html) |
| dur.tint | 200ms | Background tint following the front card | [Material short4](https://api.flutter.dev/flutter/material/Durations/short4-constant.html) |

The spring values themselves are Derived: they start from these numbers and get tuned on your devices.

- **Page transitions** use each platform's own route transitions, including the iOS back swipe and Android predictive back. Datebook does not replace them.
- **Reduce Motion.** Apple asks apps to [minimise or eliminate animations](https://developer-mdn.apple.com/design/human-interface-guidelines/foundations/motion) when it is on. Android's equivalent setting is [Remove animations](https://web.dev/learn/accessibility/motion?hl=en-us). Datebook then drops the page slide, the first-run nudge and the expansion, and cross-fades in 150ms instead.
- **No decorative motion.** Apple says [don't add motion for the sake of adding motion](https://unpkg.com/apple-hig-mcp@1.1.3/content/motion.md). There's no idle animation, no confetti and no looping effect.

**Haptics: four moments only**

Android's guidance is that with haptics [less is more](https://developer.android.com/develop/ui/views/haptics/haptics-principles), and that apps should use the system's action constants. Apple asks apps to use haptics [consistently and avoid overusing them](https://developer-mdn.apple.com/design/human-interface-guidelines/patterns/playing-haptics).

| Moment | iOS | Android |
| --- | --- | --- |
| Swipe crosses the threshold | Light impact | VIRTUAL\_KEY |
| Card saved | Success notification feedback | CONFIRM |
| Card ticked or unticked in import/export | Selection changed | CLOCK\_TICK |
| First card lands after Back to today (D76) | Light impact | VIRTUAL\_KEY |

Presses, scrolling and screen changes get no haptic. Flutter's built-in HapticFeedback covers all four with system constants: `lightImpact` for the threshold and the landing, `successNotification` for a save (CONFIRM on Android 11 and later) and `selectionClick` for a tick. Android's GESTURE\_THRESHOLD\_ACTIVATE would need a platform channel for little difference, so it is left out unless device testing says otherwise ([spec 005 plan](../../specs/005-coming-up/plan.md#decisions)).

## Gestures and navigation

The system's edge gestures always win over the card swipe. Datebook never intercepts back navigation.

**The conflict to design out.** A sideways card swipe competes with the iOS back swipe from the left edge and with Android's back gesture from either edge. Apple says to [avoid conflicting with gestures that access system UI](https://developer.apple.com/design/human-interface-guidelines/gestures.md), and its documentation states that [system screen-edge gestures should take precedence](https://developer.apple.com/tutorials/data/documentation/uikit/uiviewcontroller/preferredscreenedgesdeferringsystemgestures.md). Android's predictive back guidance says to [avoid adding touch gestures or drag targets under the system gesture areas](https://developer.android.com/design/ui/mobile/guides/patterns/predictive-back).

- A card drag starts only if the touch begins outside the system gesture insets. Flutter reports these as MediaQuery.systemGestureInsets on Android; on iOS a 20pt edge zone is reserved (Derived).
- The card is at least 20pt from the screen edge anyway, so a touch on the card is never an edge touch.
- Datebook never defers system gestures. The deferral setting is meant for [immersive apps such as games](https://developer.apple.com/tutorials/data/documentation/uikit/uiviewcontroller/preferredscreenedgesdeferringsystemgestures.md), which Datebook isn't.

**Navigation model**

| From | Action | To | How it animates |
| --- | --- | --- | --- |
| Coming up | Tap "Circles" in the segmented control | Circles | Cross-fade, 200ms. These are two peers, not a hierarchy |
| Circles | Tap a circle card | That circle's stack | Platform push transition |
| Circle stack | iOS edge swipe or Android back | Circles | Platform pop, predictive on Android |
| Any stack | Tap a card | Card detail | spring.expand from the card's own frame |
| Any stack | Tap + in the bottom bar | New card sheet | Platform modal sheet |
| Coming up (root) | Android back | Home screen | System back-to-home animation, never intercepted |

On Android, Flutter sends the OS back button to the app to [pop the top route](https://docs.flutter.dev/platform-integration/platform-adaptations); on iOS the edge swipe does the same. To qualify for Google's app excellence programme, an app must [keep the predictive back-to-home animation enabled](https://developer.android.com/distribute/aep/aep-req-predictive-background), so the root screen never handles back itself.

**Gesture vocabulary**

- **Swipe sideways:** next or previous card.
- **Tap:** open the card.
- **Long press:** options menu.
- **Swipe down on an open card or a sheet:** close it, the platform's standard dismiss.
- No double taps, no multi-finger gestures and no hidden swipes on other elements.

## Inputs and keyboard

The keyboard appears for exactly two things: a person's name and an optional note. Everything else is picked, imported or tapped.

Apple's advice is to [pre-gather as much information as possible](https://developer.apple.com/design/human-interface-guidelines/entering-data.md) and to [minimise text input](https://developer-mdn.apple.com/design/human-interface-guidelines/components/selection-and-input/text-fields), using pickers for dates.

| Input | How it's entered | Keyboard? |
| --- | --- | --- |
| People and dates | Imported from Contacts or Calendar | No |
| Photo | System photo picker, no full library permission needed | No |
| Name | One text field, written onto the card itself; word capitalisation on | Yes |
| Date | iOS wheel picker or Material date picker, year optional | No |
| Occasion | Birthday, Anniversary, In memory or Other, from a pop-up button on iOS or an exposed dropdown menu on Android (D89) | No |
| Circle | The same control as the occasion (D89) | No |
| Colour | Seven swatches | No |
| Note | Multi-line text, optional | Yes |

The system photo picker runs outside the app and is [private by default](https://developer.apple.com/documentation/photokit/delivering-an-enhanced-privacy-experience-in-your-photos-app.md), so Datebook never asks for photo library access.

**The keyboard never distorts the screen**

- Flutter's default behaviour is to [resize the screen body to avoid the keyboard](https://api.flutter.dev/flutter/material/Scaffold/resizeToAvoidBottomInset.html). On the New card screen this is turned off, so the card is never squashed.
- Instead, the whole card moves up by exactly the amount needed to keep the name field 16pt above the keyboard. The amount is read from the keyboard's height (viewInsets) and the move animates with the keyboard.
- If the card is already clear of the keyboard, nothing moves.
- Return on the keyboard confirms the name and closes the keyboard. Tapping anywhere outside the field also closes it.
- On Android, edge-to-edge includes the keyboard inset, so the same rule applies on both platforms.

## Notifications

Datebook sends one digest a month and asks permission only when the person has something worth being reminded of. The system draws and animates every notification; the app only decides when and what.

**When to ask**

- Never at first launch. Apple says to [avoid requesting permission at launch](https://developer.apple.com/design/human-interface-guidelines/privacy.md) and to wait until people use a feature that needs it.
- Ask right after the person saves their first card or finishes an import. One sentence on a card first, "Get one quiet note a week before each month starts", then the system prompt.
- Android 13 and later lets the app [choose when to show the prompt, and recommends explaining why first](https://developer.android.com/guide/topics/ui/notifiers/notification-permission).
- If declined: no nagging. Settings shows "Monthly digest is off" with Turn on notifications, which opens Datebook's page in the system settings (or shows the system prompt if Datebook has never asked, D98).

**What it says**

- Apple asks for [concise, informative notifications](https://developer-rno.apple.com/design/human-interface-guidelines/components/system-experiences/notifications) and warns against [sending several for the same thing](https://developer.apple.com/design/human-interface-guidelines/notifications.md).
- Title: "December". Body: "Mum turns 60 on the 10th, Arjun & Priya 10 years on the 14th, and 2 more."
- No emoji, no exclamation marks, no promotion.

**Platform settings**

| Setting | iOS | Android |
| --- | --- | --- |
| Urgency | Active, the default: shows immediately, lights the screen and can play a sound, but [doesn't break through Focus](https://developer.apple.com/tutorials/data/documentation/usernotifications/unnotificationinterruptionlevel/active.md) | One channel, "Monthly digest", default importance |
| Icon | App icon, drawn by the system | Small icon as a white silhouette on transparency; colour icons [render as a white blob](https://meta.discourse.org/t/android-push-notification-icon-requirements/117317/3) |
| Grouping | One thread, "digest" | One channel |
| Tap | Opens Coming up with that month's first card in front | Same |
| Time Sensitive | Never used. Apple reserves it for [notifications relevant in the moment](https://developer-rno.apple.com/design/human-interface-guidelines/patterns/managing-notifications) | — |

**Opening from a notification.** The iOS launch screen is a plain background in the card stack's colour. Apple asks for a launch screen [nearly identical to the first screen](https://developer-rno.apple.com/design/human-interface-guidelines/patterns/launching) to avoid a flash, and says it isn't a branding opportunity.

## Journeys

Each journey below lists every press and what the person sees, with the motion and haptic tokens from the sections above. Every screen holds one context.

![Datebook journey map · 13 screens, one home](images/ux-journey-map.png)

Circles is a peer of the home stack, not a child, so switching between them cross-fades instead of pushing. Card detail opens the same way from any stack.

**Inside a circle.** Datebook uses one Wallet-style stack, not a second swipe stack and not a fanned hand. A second stack looks the same as the first, so people lose track of where they are. Apple's iOS 18 zoom transition exists to [keep the same elements on screen](https://developer.apple.com/videos/play/wwdc2024/10145/) across a move, and Android's [shared element transitions](https://developer.android.com/develop/ui/compose/animation/shared-elements) and Flutter's [Hero](https://docs.flutter.dev/ui/animations/hero-animations) do the same job, so the circle card itself becomes the lid that the people come out of (D39 to D44). A fanned hand was considered and rejected (D45): past about seven people its edges fall below the touch-target minimum, picking from it needs a scrub gesture that Apple says to [add only when necessary](https://developer.apple.com/design/human-interface-guidelines/gestures), and tilted names are harder to read.

**Circles are optional.** Nobody has to group anyone. A new card needs only a name and a date; its circle starts as No circle and stays that way unless someone changes it. Import never creates circles. Until the first circle exists, Circles shows one card that says what circles are for, with a New circle button, and nothing else in the app mentions them. Apple's onboarding guidance is to [postpone nonessential setup and provide reasonable defaults](https://developer.apple.com/design/human-interface-guidelines/onboarding) (D49).

**Empty screens are cards too.** With no cards, Coming up shows a single card, the welcome (spec 008), with one line of text, Start with an empty card and Import from Contacts. With no circles, Circles shows its intro card. This is the same pattern as Apple's [content-unavailable view](https://developer.apple.com/documentation/swiftui/contentunavailableview): a label, a short description and the actions that fill the screen (D48).

**Fewest taps.** The bottom bar holds Settings, the page dots and Add, so Add is one tap from either stack and sits within thumb reach (D47). Every main task below takes four taps or fewer, not counting typing a name.

| Journey | Steps | Taps |
| --- | --- | --- |
| First launch with import | Import from Contacts, Allow, Add, Turn on | 4 |
| First launch without import | Start with an empty card, type a name, Add the date, pick the day, Save | 4 + name |
| Add a card, no circles | +, type a name, Add the date, pick the day, Save | 4 + name |
| Add a card inside a circle | Open the circle, + in the lid, New card; the circle is already filled in | 2 more than above |
| First circle | Circles, New circle, tap a suggested name, tick people, Create | 4 + ticks |
| Add people to a circle | Open the circle, + in the lid, tick people, Done | 3 + ticks |
| Put one card in a circle | Hold the card, Add to circle, pick the circle | 3 |
| Never use circles | Nothing to do; Coming up holds every card | 0 |

**1. First launch and import**

1. The launch screen, a plain background, gives way to one welcome card: "Keep the dates that matter", with Import from Contacts (primary) and Start with an empty card.
2. Tap Import. The system Contacts prompt appears with the purpose string "Datebook reads birthdays and anniversaries to make cards. Nothing leaves your phone." Apple's guidance is to use an [active sentence that says how and why](https://glama.ai/mcp/servers/@tmaasen/apple-dev-mcp/blob/b82f0efe2115dc4539c83a2374a714a84aeb350a/content/universal/privacy.md).
3. If granted: the import preview shows a grid of mini cards. Every card with a date starts ticked and likely duplicates start unticked. The bottom bar reads "24 of 26 selected" with Add 24 cards. Each tick plays the selection haptic.
4. Tap Add. The preview closes (ease.exit) and Coming up shows the soonest card settling into place (spring.settle). The success haptic plays.
5. The notification card appears once, followed by the system prompt.
6. The welcome card's Import opens the same choice of sources as Settings; if Contacts is declined, the card stays the same and Import from Contacts says where to turn it on (the owner, 17 December 2026).

**2. Browsing the stack**

1. Touch the card: Pressed state.
2. Drag sideways: the front card slides towards the left pile while the next card rises from the stack; the stack's top edges and the left pile show which way there is more.
3. Pass half a page: the background starts tinting to the next card's colour.
4. Release: the card settles on the left pile and the dots update. Swipe right, or tap the left pile, to bring it back. At either end the row stretches and springs back, so the stack never wraps round.
5. Alternatives: tap either side of the page dots, or use the screen reader's Next card action.

**Why a dealt stack, not a throw or a carousel.** An early version sent the front card spinning off the screen, which reads as dismissing someone, with no way back. A flat carousel fixed that but lost the stack. Datebook now deals cards between two piles: the cards still to come stay stacked behind the front card with their top edges showing, and a swipe left slides the front card to a pile at the left edge, where 18pt of it stays visible. Swiping right, or tapping that edge, brings it back. Nothing tilts and nothing leaves the screen, so the movement reads as turning a page rather than discarding. It follows Apple's [page-by-page scrolling](https://developer.apple.com/design/human-interface-guidelines/scroll-views) and Android's [pager](https://developer.android.com/develop/ui/compose/layouts/pager), with Apple's advice to [show partial content at the edge](https://developer.apple.com/design/human-interface-guidelines/scroll-views) when there is more. At either end the stack stretches instead of wrapping round (D54 to D57). The first time cards appear, the front card nudges left and back once, following Apple's advice to [teach through interactivity](https://developer.apple.com/design/human-interface-guidelines/onboarding) (D58).

**Telling a circle from a person.** A person card always shows one large photo or initials sphere. A circle card never does: in its place is a folder of up to four small faces in a 2×2 tile, the same picture iOS uses for an [app folder](https://support.apple.com/108307), with a group icon and "Circle · 3 people" above it (D60). Circle cards only ever appear on the Circles side of the segmented control. On Coming up, a person who belongs to a circle carries a dot in the circle's colour with the circle's name; a person in no circle carries nothing. The name is always written, because colour is [never the only cue](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html) (D61).

**The end of the stack, and back to the start.** Three cues say the stack has ended. The last card has no edges stacked above it, so the empty space already reads as the end. Swiping further stretches and springs back (D56). After the last date sits one closing card drawn in the page's own light neutral with a faint dot pattern: "That's everyone for the next 12 months", a count of dates, and one button, Back to today (D63, D64). That button riffles the deck back like a released flip book: the dealt cards turn in from the left edge one after another, newest first, and today's card lands on top with one soft haptic tap. It takes under half a second whatever the length of the stack, because Apple asks for [brevity in feedback motion](https://developer.apple.com/design/human-interface-guidelines/motion) and warns against motion on interactions people repeat; it can be interrupted, and with Reduce Motion the deck simply fades to the first card (D65). Tapping Coming up while already on it gathers the deck the same way, matching the system's [scroll-to-top gesture](https://developer.apple.com/documentation/uikit/uiscrollview/scrollstotop) (D66).

**3. Opening a card**

1. Tap the card. It expands into its detail view from its own frame (spring.expand).
2. The detail shows dates, notes, gift ideas and Edit. Notes is the only scrollable area, using platform scroll physics.
3. Close it by swiping down, tapping Close, or using system back. It shrinks back into the stack.

**4. Adding a card**

1. Tap + in the bottom bar. The New card sheet rises with an empty card in the chosen colour.
2. Tap the sphere: the system photo picker opens. Choosing a photo fills the sphere with a 150ms fade.
3. Tap the name: the keyboard rises and the card moves up only as far as needed. Return closes it.
4. Tap the date tile: the platform date picker opens. The year is optional.
5. Pick the occasion, circle and colour. The card updates live as each changes.
6. Save becomes active once a name and date are set. Before that it is shown at 40% opacity and announced as dimmed (Derived).
7. Tap Save: the sheet closes, the new card slides into its date order in the stack, and the success haptic plays.

**5. Circles**

1. Tap Circles in the segmented control: the screen cross-fades to the circle stack.
2. Swipe through circles exactly as with people.
3. Tap a circle: it shrinks into a lid at the top and its people slide out beneath it as one overlapping stack.
4. Tap anyone's card to pull it out full size. Tap it again, swipe it down or tap the pile to put it back.
5. Back: tap the lid or its Back button, swipe from the left edge (iOS) or use Android back with its predictive preview. The people gather back into the circle card.

**6. On the day**

1. The front card reads "Today" and shows Call and Message, each 48pt tall.
2. Call opens the phone app with the number from the contact. Message opens the system message composer. Both are system screens, not in-app copies.
3. If the card has no phone number, these buttons don't appear.

**7. Opening from the digest**

1. Tap the notification. The app opens straight to Coming up with that month's first card in front. There is no splash screen and no animation beyond the system launch.

**8. Export**

1. Settings, then Export, opens a format choice: Datebook, vCard, iCalendar or CSV, each with one line on what it's for.
2. The card grid opens with everything ticked. Filter by circle, or tick and untick individual cards.
3. Tap Export: the system share sheet opens with the file.

## Known UX traps

These are the common failures on iOS, Android and Flutter that this design rules out. Each becomes a test on your four devices before release.

| Trap | Platform | How Datebook avoids it | Source |
| --- | --- | --- | --- |
| Content hidden under the status or navigation bar after targeting SDK 35 | Android 15+ | Every screen insets by system padding; tested with 3-button and gesture navigation | [Android insets tips](https://medium.com/androiddevelopers/insets-handling-tips-for-android-15s-edge-to-edge-enforcement-872774e8839b) |
| Card swipe fights the back gesture | iOS, Android | Drags never start in system gesture insets; back is never intercepted | [Predictive back design](https://developer.android.com/design/ui/mobile/guides/patterns/predictive-back) |
| Permission prompts at launch | Both | Asked only when the feature is used | [Apple privacy](https://developer.apple.com/design/human-interface-guidelines/privacy.md) |
| Keyboard covers the field or squashes the layout | Both | Resize is off; the card moves by the keyboard height instead | [Flutter resizeToAvoidBottomInset](https://api.flutter.dev/flutter/material/Scaffold/resizeToAvoidBottomInset.html) |
| Text clipped at large sizes | Both | Every screen tested at the largest size on the smallest phone | [Flutter: test the largest font on a small device](https://docs.flutter.cn/ui/accessibility/ui-design-and-styling.md) |
| Colours that only work in light mode | Both | Every token has a light and a dark value | [Apple colour](https://developer.apple.com/design/human-interface-guidelines/color.md) |
| Swipe-only features | Both | Page dots and screen-reader actions do the same | [WCAG 2.5.1](https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures) |
| Android notification icon shows as a white square | Android | Dedicated white-silhouette small icon | [Icon requirements](https://meta.discourse.org/t/android-push-notification-icon-requirements/117317/3) |
| More than 64 alerts booked; later ones silently dropped | iOS | At most 12 digests booked | [Apple forums: 64-alert limit](https://developer.apple.com/forums/thread/811171) |
| Too many notifications | Both | One a month, only for months with dates | [Apple notifications](https://developer.apple.com/design/human-interface-guidelines/notifications.md) |
| Haptic on every touch | Both | Three haptic moments only | [Android haptics](https://developer.android.com/develop/ui/views/haptics/haptics-principles) |
| A flash between launch screen and first screen | iOS | Launch screen matches the first screen's background | [Apple launching](https://developer-rno.apple.com/design/human-interface-guidelines/patterns/launching) |
| Faked glass on content | iOS | Solid cards; no blur on the stack | [Apple materials](https://developer.apple.com/design/human-interface-guidelines/materials.md) |
| Layout decided by "is this a tablet" | Both | Window size classes only | [Android window size classes](https://developer.android.google.cn/develop/ui/compose/layouts/adaptive/use-window-size-classes?hl=el) |
| Jank from expensive effects | Flutter | No Opacity widget, blur or saveLayer clipping on cards | [Flutter performance](https://docs.flutter.dev/perf/best-practices) |

## Performance and battery budget

Datebook does no work in the background and draws at most three cards at a time. That keeps every frame inside Flutter's budget.

- **Frame budget.** Flutter aims for [60fps, or 120fps on devices that support it](https://docs.flutter.dev/to/performance-overlay); at 60Hz that means about 16ms per frame for building and 16ms for rendering ([performance best practices](https://docs.flutter.dev/perf/best-practices.html)).
- **Only three cards exist.** The front card and two behind it. The rest of the stack is data, not widgets (Derived).
- **No expensive effects.** saveLayer is [an expensive operation](https://docs.flutter.dev/testing/best-practices) that Opacity and some clips trigger. Cards use colour alpha instead of the Opacity widget, rounded fills instead of clipping, and no blur.
- **const widgets wherever possible,** which let Flutter [skip most rebuild work](https://docs.flutter.dev/perf/best-practices).
- **Photos decoded at display size,** stored resized on import, never at full camera resolution (Derived).
- **No background tasks.** The digests are booked ahead with the system's notification scheduler, so the app never wakes itself. On Android they use inexact timing, so no exact-alarm permission is needed.
- **No network, no analytics, no tracking.** The app makes no network calls at all.
- **Check before each release** in Flutter DevTools' performance view, on the GrapheneOS phone, with Remove animations both on and off.

## Decision log

Every value in the app appears here. **Specified** means a guide gives the value; **Rule** means a guide sets a requirement and Datebook picks a value that meets it; **Derived** means no guide covers it, so the value is a design choice to be tested.

| ID | Area | Decision | Value | Type | Source |
| --- | --- | --- | --- | --- | --- |
| D01 | Type | Use the system font | SF Pro on Apple, Roboto on Android | Rule | [Apple typography](https://developer-mdn.apple.com/design/human-interface-guidelines/foundations/typography) |
| D02 | Type | Smallest text | 12pt (minimum allowed 11pt) | Rule | [Apple typography](https://developer.apple.com/design/human-interface-guidelines/typography.md) |
| D03 | Type | Text scaling support | Up to 200%, nonlinear on Android 14 | Rule | [Flutter TextScaler](https://docs.flutter.dev/release/breaking-changes/android-14-nonlinear-text-scaling-migration.html) |
| D04 | Colour | Text contrast | At least 4.5:1; measured lowest 4.9:1 | Rule | [WCAG 1.4.3](https://w3.org/WAI/WCAG21/Understanding/contrast-minimum.html) |
| D05 | Colour | Large text and non-text contrast | At least 3:1; initials lowest 3.8:1 | Rule | [WCAG 1.4.11](https://w3.org/WAI/WCAG22/Understanding/non-text-contrast) |
| D06 | Colour | Card colour pairs (seven, twelve since D125) | See the colour table | Derived | Checked against D04 and D05 |
| D07 | Theme | Follow the system light or dark setting | Both themes for every token | Rule | [Apple colour](https://developer.apple.com/design/human-interface-guidelines/color.md) |
| D08 | Theme | iOS dark background | Pure black | Specified | [WWDC19 Dark Mode](https://developer.apple.com/videos/play/wwdc2019/808/) |
| D09 | Theme | No wallpaper-based dynamic colour | Fixed palette | Rule | [Android colour guidance](https://developer.android.com/design/ui/mobile/guides/styles/color) |
| D10 | Shape | Radius family | Card 32, tile 16, sheet 24, controls round | Derived | — |
| D11 | Depth | No glass or gloss on cards | Solid fill | Specified | [Apple materials](https://developer.apple.com/design/human-interface-guidelines/materials.md) |
| D12 | Depth | Card shadow | 24 blur, 12% opacity. In a stack each card's shadow falls on the card above it, so two cards of one colour stay apart (the owner's report, 17 December 2026) | Derived | Wallet's stacked passes; [M3 elevation](https://m3.material.io/styles/elevation/overview) (shadows show how surfaces sit relative to each other) |
| D13 | Layout | Respect safe areas | System insets on every edge | Specified | [Apple layout](https://developer-rno.apple.com/design/human-interface-guidelines/foundations/layout) |
| D14 | Layout | Edge-to-edge on Android | Draw behind bars, inset content | Specified | [Android edge-to-edge](https://developer.android.com/training/system-ui/status) |
| D15 | Layout | Breakpoints | Under 600, 600–840, 840 and above (dp) | Specified | [Window size classes](https://developer.android.com/develop/adaptive-apps/guides/use-window-size-classes) |
| D16 | Layout | Card size | Phone width minus 28pt margins, so neighbours peek in (D55); 440pt on larger windows; 3:5 to 3:4, so the card fills the height between header and dots without scrolling | Derived | — |
| D17 | Layout | Touch targets | 48 × 48 with 8 gaps | Specified | [Android](https://support.google.com/accessibility/android/answer/7101858), [Apple 44pt](https://developer.apple.com/design/tips) |
| D18 | Layout | Spacing grid | 8pt, with 4pt half steps | Derived | — |
| D19 | Motion | Gesture-driven animation | Springs, by duration and bounce | Specified | [WWDC23 springs](https://developer.apple.com/videos/play/wwdc2023/10158/?time=900) |
| D20 | Motion | Spring values | 0.35/0.1, 0.30/0, 0.45/0 | Derived | Tuned on device |
| D21 | Motion | Enter and exit curves | Emphasized decelerate and accelerate | Specified | [Flutter Easing](https://api.flutter.dev/flutter/material/Easing-class.html) |
| D22 | Motion | Durations | 100, 150, 200ms | Specified | [Flutter Durations](https://api.flutter.dev/flutter/material/Durations-class.html) |
| D23 | Motion | Reduce Motion | 150ms cross-fades replace movement | Rule | [Apple motion](https://developer-mdn.apple.com/design/human-interface-guidelines/foundations/motion) |
| D24 | Card | Pressed state | Scale 0.98, fill 8% darker | Derived | Rule: [states distinguishable](https://m2.material.io/go/design-states) |
| D25 | Card | Swipe threshold | Superseded by D54: half a page or a fling | Derived | Tuned on device |
| D26 | Gestures | Edge gestures win | No drag starts in system insets | Specified | [Apple gestures](https://developer.apple.com/design/human-interface-guidelines/gestures.md) |
| D27 | Gestures | Back never intercepted | Predictive back left on | Specified | [Android excellence guideline](https://developer.android.com/distribute/aep/aep-req-predictive-background) |
| D28 | Gestures | Non-swipe alternatives | Page dots and screen-reader actions | Specified | [WCAG 2.5.1](https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures) |
| D29 | Haptics | Three moments only | Threshold, save, selection (a switch is a selection; D99) | Rule | [Android haptics](https://developer.android.com/develop/ui/views/haptics/haptics-principles) |
| D30 | Input | Dates by picker, never typed | Platform date picker | Rule | [Apple entering data](https://developer.apple.com/design/human-interface-guidelines/entering-data.md) |
| D31 | Input | No resize on keyboard | Card moves by keyboard height | Rule | [Flutter Scaffold](https://api.flutter.dev/flutter/material/Scaffold/resizeToAvoidBottomInset.html) |
| D32 | Privacy | Permission timing | At first use, never at launch | Specified | [Apple privacy](https://developer.apple.com/design/human-interface-guidelines/privacy.md) |
| D33 | Notifications | Frequency | One per month with dates | Rule | [Apple notifications](https://developer.apple.com/design/human-interface-guidelines/notifications.md) |
| D34 | Notifications | iOS interruption level | Active | Specified | [Apple managing notifications](https://developer-rno.apple.com/design/human-interface-guidelines/patterns/managing-notifications) |
| D35 | Notifications | Android permission | Explain, then ask, after the first card | Specified | [Android notification permission](https://developer.android.com/guide/topics/ui/notifiers/notification-permission) |
| D36 | Launch | Launch screen | Plain background matching the first screen | Specified | [Apple launching](https://developer-rno.apple.com/design/human-interface-guidelines/patterns/launching) |
| D37 | Performance | No saveLayer effects on cards | No Opacity widget, blur or saveLayer clip | Rule | [Flutter performance](https://docs.flutter.dev/perf/best-practices) |
| D38 | Performance | Frame budget | 16ms at 60Hz; 120fps where supported | Specified | [Flutter profiling](https://docs.flutter.dev/to/performance-overlay) |
| D39 | Circles | Opening a circle | The circle card shrinks into a lid and its people slide out beneath it; the lid never leaves the screen | Rule | [iOS zoom transition](https://developer.apple.com/videos/play/wwdc2024/10145/), [Android shared elements](https://developer.android.com/develop/ui/compose/animation/shared-elements), [Flutter Hero](https://docs.flutter.dev/ui/animations/hero-animations) |
| D40 | Circles | People inside a circle | One overlapping stack of upright cards; one tap pulls any card out, a second tap or a swipe down puts it back. Amended by D120: a date stack, a tap opens a card in place and a tap on the open one opens it | Rule | [Apple: tap selects](https://developer.apple.com/design/human-interface-guidelines/gestures) |
| D41 | Circles | Visible edge of each card | 76pt: the 48 touch target plus room for sphere, name and date. Replaced by D120: the stack's 64pt peek, as in All dates | Derived | From D17 |
| D42 | Circles | Going back | Tap the lid, its Back button, the iOS edge swipe or Android predictive back; people gather back into the circle card | Specified | [Apple: Back button plus edge swipe](https://developer.apple.com/design/human-interface-guidelines/gestures), [Android predictive back](https://developer.android.com/design/ui/mobile/guides/patterns/predictive-back) |
| D43 | Motion | Opening stagger | 30ms per card, first 5 cards only; Reduce Motion: 150ms cross-fade | Derived | [Apple: purposeful, optional motion](https://developer.apple.com/design/human-interface-guidelines/motion) |
| D44 | Motion | Interrupting a transition | Every open, close and pull-out reverses from wherever it is; nothing waits for an animation to end | Rule | [Apple: let people cancel motion](https://developer.apple.com/design/human-interface-guidelines/motion) |
| D45 | Circles | Fanned hand of cards | Rejected: edges fall under 44pt past about 7 people, picking needs a custom scrub gesture, tilted names read worse | Rule | [Apple: custom gestures only when necessary](https://developer.apple.com/design/human-interface-guidelines/gestures), D17 |
| D46 | Layout | Header controls | Superseded by D47: a More button kept the title on one line but made New card cost two taps | Rule | [Apple pull-down buttons](https://developer.apple.com/design/human-interface-guidelines/pull-down-buttons), D17 |
| D47 | Layout | Bottom bar | Settings on the leading side, page dots centred, Add (+) on the trailing side; the top holds only the Coming up \| Circles segmented control (D59) | Rule | [Apple page controls (centred at the bottom)](https://developer.apple.com/design/human-interface-guidelines/page-controls), [Apple toolbars (primary action trailing)](https://developer.apple.com/design/human-interface-guidelines/toolbars), [Android bottom app bar](https://developer.android.com/develop/ui/compose/components/app-bars) |
| D48 | Empty states | Empty stack | One card in the normal card shape: a label, one line of description, one primary action and at most one secondary | Specified | [Apple content-unavailable view](https://developer.apple.com/documentation/swiftui/contentunavailableview) |
| D49 | Circles | Optional grouping | No step requires a circle; new cards default to No circle; import never creates circles; Circles shows an intro card until the first one exists | Rule | [Apple onboarding (postpone nonessential setup)](https://developer.apple.com/design/human-interface-guidelines/onboarding) |
| D50 | Inputs | New circle | Suggested names (Family, School, University, Work) as one-tap choices, typing as a fallback; people picked from a grid of existing cards; Create enabled once there is a name | Rule | [Apple entering data (offer choices; enable only with required data)](https://developer.apple.com/design/human-interface-guidelines/entering-data) |
| D51 | Circles | Adding people | + in the lid opens the same picker with current members ticked, plus New card; Add to circle also sits in a card's touch-and-hold menu | Rule | [Apple gestures (touch and hold reveals more)](https://developer.apple.com/design/human-interface-guidelines/gestures), [Apple pull-down buttons (Add menu)](https://developer.apple.com/design/human-interface-guidelines/pull-down-buttons) |
| D52 | Inputs | Required fields | Name and date only; occasion defaults to Birthday, colour is picked for you, circle to No circle, year optional | Rule | [Apple entering data (prefill reasonable defaults)](https://developer.apple.com/design/human-interface-guidelines/entering-data) |
| D53 | Journeys | Tap budget | Any main task in four taps or fewer, not counting typing a name or ticking people | Derived | Journey table above |
| D54 | Stacks | Swiping | One page per swipe; cards slide with no tilt and never leave the stack; half a page or a fling commits | Rule | [Apple scroll views (page-by-page)](https://developer.apple.com/design/human-interface-guidelines/scroll-views), [Android pager](https://developer.android.com/develop/ui/compose/layouts/pager) |
| D55 | Stacks | Stack layout | Two piles: cards still to come stack behind the front card with their top edges showing (16pt and 30pt up, as in D16); the card just seen rests at the left edge with 18pt showing; 334 × 557pt keeps 3:5. Depth is shown with solid colours mixed towards the page colour, never with transparency, so no card ever shows through another; a moving card keeps its full colour until it lands | Derived | [Apple: partial content at the edge](https://developer.apple.com/design/human-interface-guidelines/scroll-views), [Android carousel peek](https://developer.android.com/develop/ui/compose/components/carousel), D16 |
| D56 | Stacks | Ends of the stack | No wrap-around; iOS rubber-bands, Android stretches | Specified | [Apple: elastic behaviour](https://developer.apple.com/design/human-interface-guidelines/scroll-views), [Flutter stretch overscroll](https://api.flutter.dev/flutter/widgets/StretchingOverscrollIndicator-class.html) |
| D57 | Stacks | Going back a card | Swipe right, tap the left neighbour's edge, or tap the page dots; screen readers get Previous and Next | Specified | [Apple page controls](https://developer.apple.com/design/human-interface-guidelines/page-controls), [WCAG 2.5.1](https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures) |
| D58 | Onboarding | First-run hint | Once, when the first cards appear: the front card nudges 28pt left and springs back; a stored flag stops it repeating | Rule | [Apple onboarding (teach through interactivity)](https://developer.apple.com/design/human-interface-guidelines/onboarding) |
| D59 | Navigation | Coming up \| Circles | Segmented control at the top: iOS sliding segmented control, Android single-select segmented button; replaces the large-title switch | Rule | [Apple segmented controls (closely related subviews)](https://developer.apple.com/design/human-interface-guidelines/segmented-controls), [Android segmented button](https://developer.android.com/develop/ui/compose/components/segmented-button) |
| D60 | Circles | Circle card look | A folder of faces: up to four members' spheres in a 2×2 tile, the way iOS shows an app folder, plus a group icon with "Circle · N people" and the name at 34pt. A person card always has one large photo or initials sphere and no group icon | Derived | [iOS app folders](https://support.apple.com/108307), D40 |
| D61 | Card | Circle mark | Dot in the circle's colour plus its name, top right; nothing when the card has no circle; "+1" for a second circle | Specified | [WCAG 1.4.1 Use of colour](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html) |
| D62 | Card | Hold menu | Every hold-menu action (Edit, Add to circle, Share, Delete) is also in the opened card; Delete last and in red. On Android a tap anywhere outside the open menu, the card included, only closes it, as M3 menus do; it never opens the card (owner's Android check, 17 December 2026) | Specified | [Apple context menus](https://developer.apple.com/design/human-interface-guidelines/context-menus), [M3 menus](https://m3.material.io/components/menus/guidelines) |
| D63 | Stacks | End of the stack | No stacked edges above the last card; stretch at the end (D56); a closing card after the last date | Rule | [Apple: make it apparent when there is more](https://developer.apple.com/design/human-interface-guidelines/scroll-views) (and so when there is not) |
| D64 | Stacks | Closing card | A light card in the page's own neutral (#FBFAF7, dark #1C1C1E) with a hairline edge and a faint dot pattern; ink text "That's everyone for the next 12 months", the number of dates, one tonal button: Back to today; no page dot of its own | Derived | Same shape as an empty-state card (D48) |
| D65 | Motion | Gathering the deck | Flip-book riffle: each dealt card turns in from its left edge (95° to flat, 160ms, ease-out) and lands on top, newest first, 55ms apart; the whole riffle stays under 0.45s however long the stack; interruptible; one soft haptic on landing; Reduce Motion: jump to the first card | Rule | [Apple motion (brevity, let people cancel, make motion optional)](https://developer.apple.com/design/human-interface-guidelines/motion) |
| D66 | Navigation | Back to the first card | Back to today on the closing card, or tap Coming up while already on it; on iOS a status-bar tap does the same | Specified | [UIKit scroll-to-top gesture](https://developer.apple.com/documentation/uikit/uiscrollview/scrollstotop) |
| D67 | Notifications | Digest timing | Sent 7 days before each month starts, covering that month, so dates early in the month still get a week's notice | Decided | [Pre-build review](pre-build-review.md) |
| D68 | Notifications | Day-before nudge | Optional per person, off by default: one notification the day before that person's date | Decided | [Pre-build review](pre-build-review.md) |
| D69 | Data | Backup | Database in iOS Application Support (covered by iCloud device backup) and included in Android Auto Backup; manual Export in Settings; no export reminders | Rule | [Android Auto Backup](https://developer.android.com/identity/data/autobackup) |
| D70 | Cards | One card per occasion | An anniversary is one shared card naming both people ("Sam & Leah"); a person with two dates gets two labelled cards; an "In memory" occasion shows no age and no celebration copy | Decided | [Pre-build review](pre-build-review.md) |
| D71 | Dates | 29 February | Shown and reminded on 28 February in non-leap years | Decided | [Pre-build review](pre-build-review.md) |
| D72 | Navigation | Finding someone | Pull down on the stack to search; tap the counter to jump to a month; a "3 of 48" counter replaces the dots once there are more than 7 cards (amends D47) | Rule | [HIG Page controls](https://developer.apple.com/design/human-interface-guidelines/page-controls) |
| D73 | Layout | Card size | Width = screen width minus two 28pt margins; height = the space between the segmented control and the bottom bar, from the safe area; card content scrolls at accessibility text sizes (amends D16, D55) | Rule | [HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout) |
| D74 | Layout | Tablets and foldables | The same deck centred at a 430pt maximum card width, in any orientation; more of both piles shows on wide screens | Decided | [Android 16 orientation and resizability](https://developer.android.com/develop/adaptive-apps/guides/app-orientation-aspect-ratio-resizability) |
| D75 | Colour | Contrast fixes | Face-sphere initials 3:1 or better in every colour; segmented-control track 6% black; closing-card button fill 10%, and a solid primary button under Increase Contrast | Specified | [WCAG 1.4.11 Non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) |
| D76 | Haptics | Riffle landing | One soft tap as the first card lands; no ticks during the riffle; the same on iOS and Android | Decided | [HIG Playing haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics) |
| D77 | Visual | iOS 26 look | Datebook's own visual language on both platforms, with no Liquid Glass imitation; native UI only for system sheets and prompts | Decided | [Flutter on the latest iOS](https://docs.flutter.dev/platform-integration/ios/ios-latest) |
| D78 | Scope | Widgets | Home-screen widgets ship in v1 on iOS and Android | Decided | [Pre-build review](pre-build-review.md) |
| D79 | Privacy | Crash reports | App Store Connect and Play Console only; no crash SDK, so both privacy labels stay "Data Not Collected" | Decided | [Pre-build review](pre-build-review.md) |
| D80 | Stacks | Depth tones | The first card behind mixed 25% towards the page colour, the second 50%, the left pile 40%; solid colours, never transparency | Derived | D55, tuned on device |
| D81 | Stacks | Background tint | The page colour mixed 12% towards the front card's colour, changing over dur.tint when the page dots move | Derived | [Card states](#the-card), tuned on device |
| D82 | Card | Sphere shading | A diagonal fill from the card colour mixed 55% towards its ink (top left) to 70% (bottom right); in dark mode from the card colour mixed 15% towards its ink to 20% towards black. White initials measure at least 3.9:1 in light and 6.1:1 in dark (D88) | Derived | D05 |
| D83 | Card | Closing card pattern | 1.5pt dots on a 12pt grid, in the card's ink mixed 6% into its fill | Derived | D64 |
| D84 | Inputs | Card editor header | Cancel, title and Save in one bar, the title dropping under the buttons only when the three can't share a line. Under it the card is the hero, laid out as on the card itself: the header row (the countdown, In 4 days, Today or Tomorrow, top left once there is a date; the circle mark top right, including the circle a new card is being added to), then the photo (which is the photo button, 128pt, shrinking with larger text to 72pt) centred above the name in the card's name style and what the date means, at least 3:4 of its width tall (or 45% of the window's height, whichever is less). Side by side only when the window is under 480pt tall. The name follows the card's name rule (D87), and the lines under it shrink with it, never past the name nor below their 100% size | Rule | [HIG Layout ("Order content by relative importance… place the most important items near the top"; "horizontally adjacent views may need to stack vertically")](https://developer.apple.com/design/human-interface-guidelines/layout), [HIG Sheets (Cancel leading, Done trailing in the top toolbar)](https://developer.apple.com/design/human-interface-guidelines/sheets), [HIG Typography ("keep text truncation to a minimum")](https://developer.apple.com/design/human-interface-guidelines/typography), [UILabel adjustsFontSizeToFitWidth](https://developer.apple.com/documentation/uikit/uilabel/adjustsfontsizetofitwidth), [the card](#the-card) and its 480pt rule |
| D85 | Inputs | Name length | A person's name takes up to 100 characters, counted as people read them (grapheme clusters), with a counter only in the last 10. 100 leaves room for given, middle and family names in every naming tradition while keeping the card's layout bounded | Decided | [NHS Data Dictionary, PERSON FULL NAME (max 70)](https://v2.datadictionary.nhs.uk/data_dictionary/data_field_notes/p/person_full_name_de.asp@shownav=1.html) as the baseline, raised by the owner on 15 December 2026; [W3C, Personal names around the world](https://w3.org/International/questions/qa-personal-names) (fields long enough for long names; don't count bytes) |
| D86 | Inputs | Removing a photo | With a photo, tapping it opens an action sheet: Choose another photo, Remove photo (destructive) and Cancel; on Android the same choices in a modal bottom sheet. Without a photo, a tap opens the picker. A removed photo's file goes only when the card is saved | Rule | [HIG Action sheets ("offer choices related to an intentional action"; Cancel at the bottom; destructive style)](https://developer.apple.com/design/human-interface-guidelines/action-sheets), the Contacts photo editor |
| D87 | Type | Long names | Everywhere, a name wraps only between words, and a word wider than its line shrinks to fit, to 75% of its size at most; only a word still too wide at 75% wraps inside itself. On the card (Coming up and the editor's card) the name takes as many lines as the card has room for, never fewer than two: past two, the sphere shrinks first to give it room (to 96pt on Coming up, 72pt in the editor), and only when that isn't enough does the last line that fits end in an ellipsis. The footer always stays on the card. The full name is always in the detail, the editor's name field and for screen readers. The detail's title has no line limit | Rule | [UILabel minimumScaleFactor (shrink to a floor, then truncate)](https://developer.apple.com/documentation/uikit/uilabel/minimumscalefactor), [HIG Typography ("keep text truncation to a minimum"; 11pt smallest)](https://developer.apple.com/design/human-interface-guidelines/typography), [the card](#the-card), D02, D85 |
| D88 | Colour | Dark card colours | Each dark card colour has about 1.5 times its earlier saturation (OKLCH chroma) and is a little lighter, with the same ink, so cards read as colours rather than browns on a black page. Ink measures at least 7.6:1, secondary text 5.1:1 and white initials 6.1:1 | Decided | [HIG Dark Mode (colours that stay vibrant on dark backgrounds)](https://developer.apple.com/design/human-interface-guidelines/dark-mode), D04, D05, chosen by the owner from a side-by-side mock at the device check on 15 December 2026 |
| D89 | Inputs | Editor choices | The editor's fields sit in grouped rows: on iOS an inset grouped list, each choice a row whose value is a pop-up button opening the system menu with a checkmark on the current value; on Android the same grouped rows in Material containers, each choice a row whose value opens a Material menu with a checkmark on the current value (amended by the owner's Android direction on 15 December 2026; first an exposed dropdown menu). Every tappable row stands apart from the page | Rule | [HIG Pop-up buttons ("a flat list of mutually exclusive options")](https://developer.apple.com/design/human-interface-guidelines/pop-up-buttons), [HIG Lists and tables (inset grouped)](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables), [Material 3 menus (exposed dropdown menu)](https://m3.material.io/components/menus/guidelines), the same grouping spec 009 uses for Settings; found at the device check on 15 December 2026 |
| D90 | Inputs | Confirming Delete and Discard | On iOS an action sheet: the red action (Delete, Discard changes), then Cancel at the bottom; on Android a Material dialog with Cancel and the action | Rule | [HIG Action sheets ("offer choices related to an intentional action")](https://developer.apple.com/design/human-interface-guidelines/action-sheets), [Material 3 dialogs](https://m3.material.io/components/dialogs/guidelines), the Contacts Delete Contact sheet, D86 |
| D91 | Colour | Dark card tones | All seven dark card colours sit at the same lightness, HCT tone 30, keeping each colour's dark hue and chroma and the same inks, so no colour looks heavier on the dark page. Lilac and rose get lighter, sky a little; the other four barely move. Ink measures at least 7.3:1, secondary text 4.9:1 and white initials 6.4:1 | Rule | [Material colour roles (one tone per role; dark containers at tone 30, their text at tone 90)](https://github.com/material-foundation/material-color-utilities/blob/main/typescript/dynamiccolor/color_spec_2021.ts), [Android colour guide](https://developer.android.com/design/ui/mobile/guides/styles/color), [HIG Dark Mode (7:1 for custom colours)](https://developer.apple.com/design/human-interface-guidelines/dark-mode), D04, D05, D88; the dark-mode evidence review of 15 December 2026, approved by the owner the same day |
| D92 | Colour | Form colours and text levels | The editor uses the platforms' own form colours. On iOS it is a sheet at the elevated level: `systemGroupedBackground` behind the groups and `secondarySystemGroupedBackground` for them (#1C1C1E and #2C2C2E in dark, #F2F2F7 and white in light, as in Calendar's New Event). Text has three levels: typed text, values and row titles at `label`; a label above a value (Name, Colour), section headers and footers at `secondaryLabel`; a hint at `placeholderText`, only inside a field. Android has the same structure in Material's nearest neutral tones: the sheet at tone 94 in light and 12 in dark, the groups at tone 100 and 17 (white and #2A2A2A), `onSurfaceVariant` tone 30 in light and 80 in dark for the second text level, a hint at `onSurfaceVariant` in a lighter alpha, and `outlineVariant` tone 80 and 30 for dividers. The date is a row that shows its value, like Calendar's Starts row, and opens the date picker. No field is drawn with a full-strength stroke | Rule | [HIG Color (grouped background and label colours)](https://developer.apple.com/design/human-interface-guidelines/color), [HIG Dark Mode (base and elevated backgrounds)](https://developer.apple.com/design/human-interface-guidelines/dark-mode), [Material colour roles](https://github.com/material-foundation/material-color-utilities/blob/main/typescript/dynamiccolor/color_spec_2021.ts), [Material 3 lists](https://m3.material.io/components/lists/guidelines), Material 3 Expressive containers (platform strategy), D84, D89; the dark-mode evidence review of 15 December 2026, approved by the owner the same day |
| D93 | Type | Tracking on iOS | On iOS, text uses Apple's SF Pro tracking for its size (17pt −0.43, 15pt −0.23, 13pt −0.08, 12pt 0, 22pt −0.26, 28pt +0.38, 30pt +0.40) instead of Material's added letter spacing (+0.5 on body text), because Flutter doesn't apply the system's tracking itself. A style with its own tracking keeps it (the name on a card, the date tile's month). Android keeps Material's type scale | Specified | [HIG Typography, tracking values](https://developer.apple.com/design/human-interface-guidelines/typography), [Flutter typography source (Material's letter spacing)](https://github.com/flutter/flutter/blob/master/packages/flutter/lib/src/material/typography.dart); the dark-mode evidence review of 15 December 2026, approved by the owner the same day |
| D94 | Navigation | Edit in the opened card | The opened card has Close at the top left and Edit at the top right: on iOS Close and the word Edit (Close is the ✕ symbol since D96), as in Calendar's event and Contacts' card; on Android a close icon and an edit icon, as a Material top app bar's navigation icon and action. The row of actions at the bottom keeps Add to circle, Share and Delete, Delete last and red, so every hold-menu action is still in the opened card (D62) | Rule | [HIG Navigation bars (Edit on the trailing side)](https://developer.apple.com/design/human-interface-guidelines/navigation-bars), [Material 3 top app bar (navigation icon leading, actions trailing)](https://m3.material.io/components/top-app-bar/guidelines), Calendar and Contacts on iOS 26, D62; the device check on 15 December 2026, approved by the owner the same day |
| D95 | Inputs | Editor rows | On iOS a text field shows its name as a placeholder inside the field (Name, Second person, Label) rather than a floating label, as Reminders' "Title or Describe Reminder"; on Android the floating label stays, because Material asks for a label that stays visible. Each non-text row has a leading icon from the platform's set (Occasion a gift, Date a calendar, Include the year a number sign, Remind me the day before a bell, Colour a palette, a paintbrush on iOS whose icon set has no palette, Circle a group), as Reminders' rows. Remind me the day before sits in the date group with the date and the year, as Reminders groups its alarm with Date and Time; Colour and Circle form the card's group. Delete is a centred red row in its own group with no icon, as Calendar's Delete Event and Contacts' Delete Contact. The Circle row shows only once a circle exists | Rule | [HIG Text fields (placeholder text)](https://developer.apple.com/design/human-interface-guidelines/text-fields), [HIG Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables), [Material 3 text fields (labels)](https://m3.material.io/components/text-fields/guidelines), Reminders, Calendar and Contacts on iOS 26, D89, D92; the device check on 15 December 2026, approved by the owner the same day |
| D96 | Navigation | Bar buttons | Closing and cancelling use the platform's close symbol, not a word. On iOS the opened card's Close and the editor's Cancel are the standard ✕ (xmark), the editor's Save is the standard ✓ (checkmark) in the prominent, tinted style on the trailing side, dimmed until the card can be saved, and Edit stays the word Edit because Apple keeps text for actions a symbol doesn't show well. On Android the opened card keeps its close and edit icons, and the editor shows a close icon on the leading side and the word Save on the trailing side, as a Material full-screen dialog. A symbol and a word never share one button, and each symbol button keeps its spoken name (Close, Cancel, Save) and a 44pt target. Amends D84's and D94's buttons | Rule | [HIG Toolbars ("Use the standard Back and Close buttons… don't use a text label that says Back or Close"; "Prefer simple, recognizable symbols… except for actions like edit"; "Use the .prominent style for key actions such as Done"; "Keep actions with text labels separate")](https://developer.apple.com/design/human-interface-guidelines/toolbars), [HIG Icons, standard icons (Done and Save checkmark; Cancel and Close xmark)](https://developer.apple.com/design/human-interface-guidelines/icons#Standard-icons), [HIG Sheets (Cancel leading, Done trailing)](https://developer.apple.com/design/human-interface-guidelines/sheets), [Material 3 dialogs (full-screen dialog: close icon and a text confirming action)](https://m3.material.io/components/dialogs/guidelines), D84, D94; approved by the owner on 15 December 2026 |
| D97 | Navigation | Bar buttons and row rhythm | Bar buttons sit on a container, as in Reminders and Calendar on iOS 26. On iOS ✕ is a 44pt circle and Edit a 44pt capsule on a light fill (the system's secondary fill in the editor; the card's ink at low opacity on the opened card), and ✓ is a 44pt circle in the prominent fill; their symbols are 20pt and semibold, as bar symbols are, rather than thin. On Android the same buttons are Material's tonal icon buttons, and Save is a filled button with the word. Every row in the card's first group leads with an icon so text fields line up with the rows between them (Name a person, With two people, the Other date's label a tag); row icons are 20pt to match the body text. Rows are at least 52pt tall on iOS, as Reminders' rows on iOS 26 measure, and Material's 56dp on Android; groups are 24pt apart. Bars sit 16pt from the screen's edges, with 16pt between the opened card's bar and its header. On iOS a choice row's ⌃⌄ is in the value's colour at about its cap height, and its menu hangs from the ⌃⌄ at the row's trailing edge, as a pop-up button's menu (the device check later on 15 December 2026). Amends D95 (text fields without icons) and D96 (bare symbols) | Rule | [HIG Toolbars ("Prefer using standard components in a toolbar"; prominent style for Done)](https://developer.apple.com/design/human-interface-guidelines/toolbars), [HIG Layout ("Give content room to breathe")](https://developer.apple.com/design/human-interface-guidelines/layout), [HIG SF Symbols (weights match adjacent text)](https://developer.apple.com/design/human-interface-guidelines/sf-symbols), [Material 3 icon buttons (filled tonal)](https://m3.material.io/components/icon-buttons/guidelines), [Material 3 lists (one-line item 56dp)](https://m3.material.io/components/lists/specs), Reminders' Reminder Details and Calendar's reminder card on iOS 26 measured from the owner's screenshots of 15 December 2026, D95, D96; asked for by the owner the same day |
| D98 | Navigation | Settings | Settings is a sheet over Coming up with ✕ and its title, as the editor, because changes apply at once; three groups: the monthly digest (a switch with its line, and the time while it is on), Export with a line on the phone's own backup, and About (version, licences, "Nothing leaves your phone."). With notifications off it says so, and Turn on notifications shows the system prompt if Datebook has never asked, else opens Datebook's page in the system settings (spec 009) | Rule | [HIG Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets), [HIG Toggles (a switch can reveal related settings)](https://developer.apple.com/design/human-interface-guidelines/toggles), [HIG Settings](https://developer.apple.com/design/human-interface-guidelines/settings), [Android notification permission](https://developer.android.com/develop/ui/views/notifications/notification-permission) |
| D99 | Input and motion | Android check fixes | From the Android check on 15 December 2026 (owner): without a year, Android picks the date on a Month and a Day wheel in a Material dialog of a fixed width (29 February included), as Android's own Contacts picks a birthday, because Material's calendar always shows a year (first a Month and a Day menu, which looked plain and jumped in width between months); with a year it keeps the calendar. Material switches give the selection click that iOS's switch gives by itself. The editor's keyboard closes on a tap outside a field and when the form scrolls. The opened card's content scrolls under the status bar and Close and Edit, fading out at the top, as Wallet's passes, instead of being cut at the bar | Decided | [AOSP Contacts' date picker (Month and Day NumberPickers)](https://github.com/aosp-mirror/platform_packages_apps_contacts/blob/master/res/layout/date_picker.xml), [Android haptics principles](https://developer.android.com/develop/ui/views/haptics/haptics-principles), [Flutter keyboardDismissBehavior](https://api.flutter.dev/flutter/widgets/ScrollView/keyboardDismissBehavior.html), [HIG Materials (content scrolls under bars)](https://developer.apple.com/design/human-interface-guidelines/materials) |
| D100 | Circles | The Circles side as built | Coming up and Circles stay built side by side and cross-fade in 200ms, so each keeps its place. The circles are Coming up's deck with circle cards (spec 010 FR-003), and with none, one intro card with New circle. New circle is a sheet like the editor's (✕, the title, Create dimmed until there is a name): a name field, the suggested names under it as one-tap choices (tinted capsules on iOS, Material suggestion chips on Android), and everyone as a grid of faces to tick. On the Circles side + is a pull-down with New card and New circle. Add to circle is enabled in the hold menu and the opened card; it lists the circles, the card's own ones ticked and dimmed, then New circle, in an action sheet on iOS (the system context menu has no submenus here) and a simple dialog on Android. A circle card's hold menu has Edit circle, which opens the same sheet with its members ticked, its name editable and New card first in the grid, and Delete circle, confirmed, which keeps the people and their cards. A new circle takes the colour fewest circles have | Rule | [HIG Pull-down buttons (Add menus)](https://developer.apple.com/design/human-interface-guidelines/pull-down-buttons), [HIG Menus (keep items stable, dim the unavailable)](https://developer.apple.com/design/human-interface-guidelines/menus), [HIG Action sheets](https://developer.apple.com/design/human-interface-guidelines/action-sheets), [M3 chips (suggestion chips)](https://m3.material.io/components/chips/guidelines), [M3 dialogs (simple dialog)](https://m3.material.io/components/dialogs/guidelines), D49 to D51, D60; spec 010 plan, reviewed by the owner on 16 December 2026 |
| D101 | Circles | Inside a circle as built | Tapping a circle card pushes the circle's screen, and the card flies up into its lid (a Hero that cross-fades the card into the lid and follows the back swipe). The lid is the circle card made short: Back on the leading side (the chevron on iOS, the arrow on Android, each a 44pt container button as D97), the 2 × 2 folder, the name with "Circle · N people", and + (Add people) on the trailing side, which opens Edit circle with the members ticked and New card first. Tapping the lid also goes back. Under it the people's cards rise from beneath the lid 30ms apart (the first five), each showing 76pt: the countdown, the name and a small face, since inside a circle the circle mark would say nothing. A tapped card opens as the opened card (story 2.2), which Close and a swipe down put back; it covers the screen as everywhere else, so there is no pile edge to tap. Back, a tap on the lid, the iOS edge swipe from the leading 20pt and Android's predictive back all gather the cards, and each follows the finger and reverses if let go early. Only the page's tint fades; the cards and the lid move. With Reduce Motion the screen cross-fades in 150ms with no flight | Rule | [HIG Toolbars (standard Back button)](https://developer.apple.com/design/human-interface-guidelines/toolbars), [Flutter Hero animations](https://docs.flutter.dev/ui/animations/hero-animations), [Android predictive back](https://developer.android.com/guide/navigation/custom-back/predictive-back-gesture), [HIG Motion (let people cancel; make motion optional)](https://developer.apple.com/design/human-interface-guidelines/motion), D41, D43, D44, D97, D100; spec 010 plan |
| D102 | Navigation | Search and jump as built | On Coming up, a pull down on the stack past 64pt, or the magnifying glass in the bottom bar before +, opens search: the field rises above the keyboard, with ✕ beside it on iOS as Notes and Mail have, and on Android a Material search bar pill with a back arrow at the bottom too, so both keep it near the thumb. Before typing, the stack is dimmed behind; results show from the first letter, soonest first, as rows with the face, the names, and what and when; a tap moves the stack to that card. No match says "No one called ‘…’" with Add a card, which carries the typed name into the editor. Names match anywhere, ignoring case and accents. The counter (more than seven cards) opens Jump to a month: the next 12 months as a three-column grid in a bottom sheet, each with its number of dates, empty months dimmed. A move of more than eight cards lands eight short and springs the rest. Search isn't on the Circles side, and no searches are kept. Amends D47: Coming up's bottom bar is Settings, the counter, Search and + | Rule | [HIG Search fields ("Place search at the bottom if there's room"; a toolbar search "animates into a search field above the keyboard"; "start search immediately when a person types")](https://developer.apple.com/design/human-interface-guidelines/search-fields), [WCAG 2.5.1 Pointer gestures](https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures.html), [M3 search](https://m3.material.io/components/search/guidelines), [M3 bottom sheets](https://m3.material.io/components/bottom-sheets/guidelines), D47, D57, D72; spec 011 plan |
| D103 | Data in | Import preview as built | Settings has Import above Export; it opens the sources in an action sheet on iOS and a bottom sheet on Android, in the order a file, Calendar, Contacts, so a Datebook backup leads and Contacts comes last (the owner's choice, 17 December 2026), with a line saying which files Datebook reads (the review of 16 December 2026). A source opens one preview sheet: ✕, the source as its title ("From a file") and Select all or Select none; the cards as mini cards in two columns, each row as tall as its fuller card, with the card's colour, face, names, what it is, the date and a tick in the corner (filled when ticked, an empty ring when not); "Already in Datebook" or "Updates a card" under the date. Likely duplicates start unticked. The bottom bar says "5 of 6 selected" with Add 5 cards, the prominent button, dimmed at none. Left-out entries are counted under the cards. A file it can't read, a newer Datebook file and an empty file each say so in one line with Done. Add saves in one go, plays the save haptic, closes the sheet and moves Coming up to the soonest imported card, and the notifications explanation follows as after a first card | Rule | [HIG Action sheets](https://developer.apple.com/design/human-interface-guidelines/action-sheets), [M3 bottom sheets](https://m3.material.io/components/bottom-sheets/guidelines), [HIG Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets), [HIG Toggles (a checkmark for selection in collections)](https://developer.apple.com/design/human-interface-guidelines/toggles), [M3 checkbox and selection](https://m3.material.io/components/checkbox/guidelines), journey 1, D86, D90, D97, D100; spec 012 plan |
| D104 | Navigation | Search with no results | "No results for “…”" with "Check the spelling or try a new search." under it, then **Add a card for “…”** as a tinted capsule on iOS (as Edit, D97) and a tonal button on Android, carrying the typed name into the editor. Amends D102 | Rule | [SwiftUI ContentUnavailableView.search](https://developer.apple.com/documentation/swiftui/contentunavailableview/search), [HIG Buttons (tinted style)](https://developer.apple.com/design/human-interface-guidelines/buttons), [M3 buttons (filled tonal)](https://m3.material.io/components/buttons/guidelines), D97; review of 16 December 2026, approved by the owner the same day |
| D105 | Navigation | Segmented control | On iOS the selected segment is white with a soft shadow in light mode and grey #636366 in dark, on the system's fill track, as `UISegmentedControl` draws it, so it stands out on the tinted page (D81); on Android Material's segmented button colours | Rule | [HIG Segmented controls](https://developer.apple.com/design/human-interface-guidelines/segmented-controls), [M3 segmented buttons](https://m3.material.io/components/segmented-buttons/guidelines), D47, D81; review of 16 December 2026, approved by the owner the same day |
| D106 | Circles | Circle colour | New circle and Edit circle have a Colour row with the seven card colours; a new circle starts on the one fewest circles have | Decided | D04 to D06, D100; review of 16 December 2026, approved by the owner the same day |
| D107 | Circles | Circle card content | The folder clusters faces by count, as iMessage group photos do: one large face, two overlapping, three in a triangle, four in the 2 × 2 grid. Under the name, the circle's next date ("Mum's birthday is in 12 days"). A circle with no one shows a dashed empty folder, "No one in this circle yet" and Add people. Amends D60 | Rule | Messages' group conversation photos on iOS 26, [HIG Writing (empty states that say what to do)](https://developer.apple.com/design/human-interface-guidelines/writing), D60; review of 16 December 2026, approved by the owner the same day |
| D108 | Circles | Closing card | After the last circle, a card says "That's all your circles" with New circle and Back to the first circle, as Coming up's closing card (New circle removed by D114) | Rule | D64, D100; review of 16 December 2026, approved by the owner the same day |
| D109 | Card | Circle mark as a link | The circle mark is a small tinted capsule with the dot and the name, a 44pt target, and a tap opens the circle; with more circles "+1" stays inside it and a tap asks which. Amends D61 | Rule | [HIG Buttons (44pt targets)](https://developer.apple.com/design/human-interface-guidelines/buttons), [WCAG 1.4.1](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html), D61; review of 16 December 2026, approved by the owner the same day |
| D110 | Circles | Editing from a circle | A card in a circle's pile has the hold menu (D62), so Edit is two steps as on Coming up; saving from it returns to the pile | Rule | [HIG Context menus ("provide access to frequently used functionality")](https://developer.apple.com/design/human-interface-guidelines/context-menus), [HIG Sheets (return people to where they were)](https://developer.apple.com/design/human-interface-guidelines/sheets), D62, D101; review of 16 December 2026, approved by the owner the same day |
| D111 | Inputs | Circles in the editor | Every card's editor has a Circles row once a circle exists, valued "Family, Work" or "None", opening the Add to circle tick list. Amends D95 | Rule | [HIG Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables), D95, D100; review of 16 December 2026, approved by the owner the same day |
| D112 | Circles | Add to circle as a toggle, and a quick New circle | In Add to circle the card's own circles are ticked, not dimmed; tapping one takes the card's people out of it and keeps their cards. New circle there opens an alert with one name field ("Enter a name for this circle."), Cancel and Create, dimmed until there is a name; Create makes the circle with the card's people and the least-used colour, and you stay on the card. Amends D51 and D100 | Rule | [HIG Menus (a checkmark shows an item's on state; choosing it toggles)](https://developer.apple.com/design/human-interface-guidelines/menus), [HIG Alerts (an alert can include a text field)](https://developer.apple.com/design/human-interface-guidelines/alerts), Photos' New Album prompt, [M3 dialogs](https://m3.material.io/components/dialogs/guidelines); owner's second review of 16 December 2026 |
| D113 | Circles | The empty folder is a button | On a circle with no one in it, the dashed folder with the person and plus opens Edit circle, as Add people does, since it looks like it adds | Rule | [HIG Buttons (make it look tappable only if it is)](https://developer.apple.com/design/human-interface-guidelines/buttons), D107; owner's second review of 16 December 2026 |
| D114 | Circles | Closing card without New circle | The circles' closing card keeps its title, count and Back to the first circle; New circle lives on + only. Amends D108 | Rule | D47 (+ adds), D108; owner's second review of 16 December 2026 |
| D115 | Navigation | All dates | A toggle in Coming up's bottom bar shows All dates in place (D121; a calendar button opening a sheet until 17 December 2026): the next 12 months, each under its name as a large heading with its number of dates, and its cards as a stack in their own colours, each overlapping the one before as inside a circle (D40). Every card shows its face, names, "Turns 61 · 12 Jan" and "In 8 days"; one card shows whole with its date tile, meaning and weekday, at first the month's last; a tap opens another in its place (D119). The owner chose this stacks design at the third review after the grouped list looked plain on a phone. It retires the month jump from the counter (D72, D102); the owner chose this on 16 December 2026 | Rule | [HIG Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables), [HIG Collections](https://developer.apple.com/design/human-interface-guidelines/collections), [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars), [M3 lists](https://m3.material.io/components/lists/guidelines); the owner approved this design on 16 December 2026 after six rounds of mockups |
| D117 | Inputs | Add to circle stays open | Add to circle ticks or unticks a circle at once on each tap and stays open for the next, until Done, as the editor's Circles menu does; New circle closes it and asks for a name. Amends D112 | Rule | [HIG Action sheets](https://developer.apple.com/design/human-interface-guidelines/action-sheets), [M3 dialogs (a confirming action closes a list of choices)](https://m3.material.io/components/dialogs/guidelines); owner's third review of 16 December 2026 |
| D118 | Circles | The lid is Back, the name and Edit | Inside a circle the lid shows Back, the name with "Circle · N people", and Edit (the word on a capsule on iOS, the tonal edit icon on Android, as on the opened card, D96, D97), which opens Edit circle. The folder of faces and + go: + read as "add" yet opened the editor, and the faces repeated the pile below. Amends D101 | Rule | [HIG Buttons (a label says what happens)](https://developer.apple.com/design/human-interface-guidelines/buttons), D96; owner's third review of 16 December 2026 |
| D119 | Navigation | A card from All dates opens in place | Each month in All dates shows one card whole, at first its last, which nothing covers (the owner tried the soonest on 17 December 2026 and went back to the last the same day: the first card open looked odd). A tap on another opens it in place while the open one folds, in one spring, as passes do in Wallet; tapping the open card does nothing. The next card lies over the open card's bottom edge with no gap, as everywhere in the stack. Nothing opens over the list, and Edit and the actions stay on Coming up. All dates no longer closes to move Coming up's stack, which stays where it was. All dates is a quick look ahead, so a peek keeps the month in view. The owner chose this over opening the full card on 16 December 2026, and one open card per month with no gap on 17 December | Rule | [HIG Disclosure controls](https://developer.apple.com/design/human-interface-guidelines/disclosure-controls), [M3 motion: container transform](https://m3.material.io/styles/motion/transitions/transition-patterns), D115; owner, 16 December 2026 |
| D120 | Circles | A circle's people are a date stack | Inside a circle the people are All dates' stack (D119), soonest first: compact cards with face, name, "Birthday · 9 Jun" and countdown, one open with its date tile, at first the last, the next card over its edge with no gap. A tap on a folded card opens it in place; a tap on the open card opens the opened card, and the hold menu stays (D110). The lid fits its content now the folder of faces is gone (D118). Amends D40 and D41, whose 76pt strips over full cards were hard to read | Rule | [HIG Disclosure controls](https://developer.apple.com/design/human-interface-guidelines/disclosure-controls), [HIG Layout (consistent layouts)](https://developer.apple.com/design/human-interface-guidelines/layout), D119; owner's fourth review of 17 December 2026 |
| D121 | Navigation | All dates switches Coming up in place | All dates is another view of Coming up's dates, so a toggle in the bar changes Coming up in place rather than opening a sheet: a calendar month grid while the cards show ("All dates"; a page with rows until the owner swapped it later on 17 December), a stack of cards while All dates shows ("Cards"; no tint, as the symbol already names where a tap goes; SF Symbols' `rectangle.stack` on both platforms, as Material has no card-stack symbol). The switch and bar stay and the counter says "N dates"; the stack keeps its place, and picking a search result goes back to it. The calendar alone read as "change the date"; paired with the card stack it reads as a view switch. The owner chose this on 17 December 2026 after mockups of a third view in the top switch, words in the bar and three calendar symbols. Amends D115 | Rule | [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars), [HIG Sheets (for a separate task)](https://developer.apple.com/design/human-interface-guidelines/sheets), [M3 icon buttons (toggle)](https://m3.material.io/components/icon-buttons/guidelines), Files' icons and list views; owner, 17 December 2026 |
| D122 | Motion | Switching to All dates and back | To All dates, the view fades in while each month's open card slides down one peek into place in the expand spring, top month first and each 30ms after the one above, the first five staggered (D43's timing, travelling one peek instead of a circle's full drop). Back to the cards, the stack fades in over the first 40% while it slides down one peek into place, at the card that was in front, in the same 450ms expand spring; nothing else is drawn, so the motion shows the deck as it is, and both directions share one move. Reduce Motion plays a 150ms fade both ways. Picking a search result moves the stack as D102 does. The owner tried the full riffle back and a staggered slide-in, then one page and a single rising card, and on 17 December 2026 asked for a two-page turn back to the card in front and every month's first card sliding in, subtler than a circle's; after trying the two-page turn they asked for a subtle top-to-bottom slide instead | Rule | [HIG Motion](https://developer.apple.com/design/human-interface-guidelines/motion) ("Add motion purposefully, supporting the experience without overshadowing it"; "Aim for brevity and precision"; "Make motion optional"), [M3 transitions, shared axis](https://m3.material.io/styles/motion/transitions/transition-patterns) (a fade with a short slide along one axis for views with a spatial relationship), D43, D121; owner, 17 December 2026 |
| D123 | Feedback | Saying an action finished, or failed | Nothing says it finished when it works: the result on screen is the confirmation. An import moves Coming up to the soonest imported card, and its preview already showed how many cards it would add. A delete says nothing when it works: the card or circle leaving is the result, as in Apple's own apps. Only failures ("Couldn't save the card. Try again.") show a note. A note is native to each platform. On iOS it is a frosted capsule at the top, below the status bar, in the page colour with a tick (or a warning symbol for a failure) and the text, as the system's own HUDs (Silent Mode, Copied), sliding down and fading in. On Android it is M3's snackbar: the inverse surface, 4pt corners, the text at the start, as wide as the screen less 16pt each side (at most 600), above the bottom bar, rising and fading in. Either stays 4 seconds, fades out, and never takes a tap, so nothing under it is blocked. A new note replaces the one showing, and screen readers hear it. No Undo, as Delete has already been confirmed. Saving or editing a card shows no note, because the card itself is the result on screen. The owner chose messages without Undo, then asked for a subtle pill instead of the edge-to-edge bar, then found the dark pill looked like a button and chose a style native to each platform, then asked to drop "Card deleted" and "Circle deleted" as noise and keep only the import's message (17 December 2026), then dropped "12 cards added" too, as it repeated the preview's count and looked out of place on Android (18 December 2026) | Rule | [M3 snackbars](https://m3.material.io/components/snackbar/guidelines) (brief updates at the bottom; at least 4 seconds), [HIG Feedback](https://developer.apple.com/design/human-interface-guidelines/feedback) (iOS has no toast; its own transient confirmations are top HUD capsules with a symbol), D90; owner, 17 and 18 December 2026 |
| D124 | Sharing | What Share on one card sends | A picture, not a file, made to be sent: 4:5 at 1080 by 1350 pixels, the card's light colour edge to edge with a soft glow behind the face and a faint edge, the face (photo or initials) on a white ring inside three thin rings that fade outwards, the names in the card's type, one line of meaning and date ("Turns 61 · 10 January", "25 years · 3 June", "In memory · 2 November"), and "Datebook" small and faint at the foot. No countdown, since the picture outlives the day it was sent, no weekday and no buttons. A remembrance day gets one ring, so it stays calm. Always the light colours, whatever the sender's theme, at the standard text size. Named after the person, such as `Mum.png`. Export stays the way to move dates to another phone. The owner chose a styled image on 17 December 2026, after Gmail on iPhone refused the one-card `.datebook`, and asked for it to be "polished, minimal and artistic" | Rule | [Apple Invites](https://www.apple.com/newsroom/2025/02/introducing-apple-invites-a-new-app-that-brings-people-together/) (a full-bleed background with the title over it), [Buffer: Instagram image sizes](https://buffer.com/resources/instagram-image-size/) (4:5 at 1080 by 1350 shows uncropped in the feed), [HIG Activity views](https://developer.apple.com/design/human-interface-guidelines/activity-views), [Android: sending simple data](https://developer.android.com/training/sharing/send) (`image/png`); owner, 17 December 2026 |
| D125 | Colour | Five more card colours | Coral, Sand, Lagoon, Periwinkle and Orchid join the seven, making twelve, shown in hue order in the editor (two rows): three petal colours, a soft beige that sits with skin tones and most photos, and a sea blue-green for beach and sky photos. Each light colour sits at the existing lightness (L* 86 to 90) and each dark one at tone 30 (D91), with ink contrast at least 7.3:1 in dark and 9.4:1 in light (the colour table). Marigold was tried and left out: its dark shade matched Butter's. Names are stored as text, so no migration is needed; an older app reading a new name falls back as for any unknown colour. The owner asked on 17 December 2026 for five more "floral or petal colours" that suit skin tones and sky, beige, greenery and sea backgrounds, then chose these five over swapping in Marigold. In dark mode Coral, Periwinkle and Orchid were the most saturated of the twelve (chroma 45) and Coral read as brick next to Peach and Rose, so the owner chose softer, dusty shades on 17 December 2026: chroma 32 at the same tone, with ink contrast 7.8:1 or better | Derived | CIELAB lightness and chroma matched to the existing pairs, WCAG 2.2 contrast (above); owner, 17 December 2026 |
| D126 | Notifications | Offering the day-before nudge | The sheet that explains notifications after the first card has one more row, a switch "Also remind me the day before each date" with the editor's bell icon, on to start with. Its body drops "Datebook sends nothing else", which the nudge would make untrue. Kept on, every card so far except "In memory" days and every new card has the nudge; each card keeps its own switch. Turned off, the cards so far lose it too. Until the sheet is answered, new cards start with it on, so the first card and a phone that answered the sheet before this change both get it; the owner's phone showed it off on 17 December 2026 because the setting had never been written. Amends D35 | Rule | [HIG Notifications](https://developer.apple.com/design/human-interface-guidelines/notifications) (let people choose the notifications they get, in context), C11 and A34; owner, 17 December 2026 |
| D127 | Cards | Marking the card on the day itself | On the day, the date tile turns to the card's ink with the month and day in the card's colour, as Calendar marks today with a filled circle, on every kind of date. A birthday or anniversary also keeps a 2pt border in its own accent colour all day, wherever the card is shown: a stronger shade of the card's hue at a fixed lightness (L* 45 in light, 75 in dark, chroma at most 45), so every colour stands out evenly and at least 3:1 against its fill. Nothing moves. "In memory" and Other days keep only the tile. "Today" stays the countdown text, so a screen reader hears nothing new. Replaces the ring and glow, and then the one loop of light round the edge, which the owner found "too fast, looks bit odd" on 17 December 2026; the owner chose the steady border | Decided | [HIG motion](https://developer.apple.com/design/human-interface-guidelines/motion) (avoid motion for its own sake), [WCAG 1.4.11 non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) (3:1), Apple Calendar and Google Calendar mark today with a static fill; owner, 17 December 2026 |
| D128 | Learning | Teaching the hold menu once | Withdrawn. A one-time note after the first card closed ("Touch and hold a card to edit, share or delete it") was built and then removed: on the owner's Android check on 17 December 2026 it was "almost unnoticeable" and not adding much value. The opened card carries the same actions (D62), so nothing depends on finding the menu | Decided | Owner, 17 December 2026 |
| D129 | Inputs | An anniversary's second person | The "With" field is a plain text field: the second person's name is typed, and Datebook suggests no names, shows no list of people and has no hint inside the field. Datebook never guesses who someone is with; a suggested partner can be wrong, outdated or painful. Typing always makes the second person on this card, or renames the one already on it. Replaces suggesting people on cards as they were typed (spec 007 story 2.1), which the owner removed on 17 December 2026 | Decided | Owner, 17 December 2026 ("Never guess, that's bad design principle, and sensitive to end users"); [HIG Text fields](https://developer.apple.com/design/human-interface-guidelines/text-fields) |
| D130 | Cards | An anniversary's photo | An anniversary has one photo of its own, chosen from its sphere in the editor with the same picker, action sheet and sizes as a person's (D86), and removed the same way. It shows wherever a card's photo shows: Coming up, a circle's stack, the opened card, search, the import preview and the image Share sends. A partner's own photo never stands in for it, and it never stands in for theirs; a circle's faces stay people's photos (D107). Without one the card shows the initials, as before | Decided | [HIG Images](https://developer.apple.com/design/human-interface-guidelines/images), Contacts and Photos on iOS (a shared moment has its own picture), D86, D107; owner, 17 December 2026 (spec 018, in v1) |

Fourteen values are Derived (D06, D10, D12, D16, D18, D20, D24, D41, D43, D53, D55, D60, D64 and the 20pt iOS edge zone). They are the ones to tune on your devices; record any change here with the reason.

**Decided** means a product choice made by the owner on 10 December 2026 after the pre-build review, rather than a value taken from a guide. D67 to D79 record those choices; where one amends an earlier row, the row says which.
