# 017. App icon

**Status:** Built; iPhone checked, Android check left · **Milestone:** M6 · **Depends on:** 015 (Story 1, scenarios 2 and 3)

The Datebook icon is a teal ring-bound planner with coloured index tabs and a birthday candle standing in for the 1 of "17": a datebook, a date and a celebration in one shape. It sits on a white tile like Calendar and Reminders, so it feels at home beside them, and its teal book and candle keep it from being mistaken for either. This spec fixes what the icon looks like, every file each platform needs, and the one scalable source they are all rendered from, so the icon can be changed later by editing a master and running one command.

The owner chose the design on 17 December 2026 after five rounds of mockups: **N4a, the teal planner**, ships. **N1b, the sage diary**, is kept as a ready alternative.

![N4a in every appearance](../../docs/reference/images/app-icon-n4a.png)
![N1b in every appearance](../../docs/reference/images/app-icon-n1b.png)

## User stories

### Story 1: The iPhone icon fits every Home Screen look (P1)

On an iPhone or iPad the person sees the planner icon whether their Home Screen is light, dark or tinted.

**Why P1:** iOS 18 and later let people pick dark and tinted icons; without our own variants the system makes a guess (015 S1.2).

**Independent test:** switch the Home Screen between Default, Dark and Tinted on iOS 18 or later.

**Acceptance scenarios**

1. **Given** a light Home Screen, **when** viewed, **then** the icon is the teal planner on a white tile.
2. **Given** a dark Home Screen, **when** viewed, **then** the icon is the same planner on a dark grey tile.
3. **Given** a tinted Home Screen, **when** viewed, **then** the icon is the grey master tinted by the system, with the same shapes.

### Story 2: The Android icon fits every launcher (P1)

On Android the icon takes the launcher's shape, and follows the wallpaper colours when themed icons are on.

**Why P1:** an Android icon that isn't adaptive sits in a white blob on most launchers (015 S1.2).

**Independent test:** view the icon on Android 8 or later with round and squircle masks, and on Android 13 or later with Themed icons on and off.

**Acceptance scenarios**

1. **Given** Android 8 or later, **when** the launcher masks icons, **then** the whole planner stays visible inside the mask, rings and tabs included.
2. **Given** Android 13 or later with Themed icons on, **when** viewed, **then** the icon is the planner silhouette in the theme's colours, with the candle 17 cut out.
3. **Given** Android 7 or earlier, **when** viewed, **then** the legacy square and round icons show the same planner.

### Story 3: Notifications show a clean mark (P1)

**Acceptance scenarios**

1. **Given** a Datebook notification on Android, **when** shown in the status bar or the shade, **then** its small icon is the white candle 17 silhouette, not a white square (015 S1.3).

## Edge cases

- **Small sizes (Settings, Spotlight, 48dp legacy).** Every element is at least 3% of the tile, and no line is thinner than the candle's stripes, so nothing disappears at 29pt or 48dp. The notification icon uses a heavier version of the candle 17 drawn for 24dp.
- **Masks.** Neither platform's art is pre-masked: iOS gets a full square and applies its own corners (Apple HIG: "Produce appropriately shaped, unmasked layers"); Android gets full 108dp layers.
- **Alpha.** The App Store rejects an icon with an alpha channel, so all three iOS images are flattened.
- **Release shrinking.** Only Dart names the notification icon, so a keep rule stops Android's resource shrinker removing it.

## Requirements

- **FR-001**: Every icon file MUST be rendered from the SVG masters in `tool/app_icon/` by `tool/app_icon/generate.sh`; no icon file is edited by hand.
- **FR-002**: Masters MUST be plain SVG on a 1024 x 1024 grid, with all text drawn as outlines, so they render the same in any SVG renderer and scale to any size.
- **FR-003**: iOS MUST ship one 1024 x 1024 PNG per appearance (default, dark, tinted) in `AppIcon.appiconset`, with no alpha channel. The tinted image MUST be greyscale on black so the system can tint it.
- **FR-004**: Android MUST ship an adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml` and `ic_launcher_round.xml`) with background, foreground and monochrome layers at 108dp in every density from mdpi to xxxhdpi, with the art inside the central 66dp safe zone.
- **FR-005**: Android MUST also ship legacy 48dp `ic_launcher` and `ic_launcher_round` PNGs for Android 7 and earlier.
- **FR-006**: Android notifications MUST use `@drawable/ic_notification`, a 24dp white silhouette on transparency, in every density.
- **FR-007**: The generator MUST also write the 512 x 512 Google Play listing icon to `tool/app_icon/store/`. The App Store listing uses the 1024 default image from FR-003.
- **FR-008**: Light and dark icons MUST keep the same shapes and colours, changing only the tile and the shadow (Apple HIG: keep features consistent across appearances).
- **FR-009**: N1b MUST stay buildable: `tool/app_icon/generate.sh n1b` renders it into the same files.

## The icon

| | N4a teal planner (ships) | N1b sage diary (alternative) |
|---|---|---|
| Tile, light | White to #F1F1F3, top to bottom | Same |
| Tile, dark | #2C2C2F to #161618 | Same |
| Book | Teal #349A93 to #2B827C, six silver rings | Sage #86AE8F to #729C7D, darker spine |
| Pages | Cream #FFFAF2 to #F3E6D6, three page lines | Same |
| Tabs, top to bottom | Coral, butter, sky | Coral, sky, butter |
| Candle 17 | Cream #FFF6EC; coral stripes; flame #FFC23D | Same |
| Shadow | 22 down, 26 blur, 18% (light) or 45% (dark) | Same |

The tab colours are the card colours from the design system (D06). The 7 is drawn for the icon, not taken from a font.

## Files

| Platform | File | Size | From master |
|---|---|---|---|
| iOS | `AppIcon.appiconset/AppIcon-light.png` | 1024 | `ios-light.svg` |
| iOS | `AppIcon.appiconset/AppIcon-dark.png` | 1024 | `ios-dark.svg` |
| iOS | `AppIcon.appiconset/AppIcon-tinted.png` | 1024 | `ios-tinted.svg` |
| Android | `mipmap-*/ic_launcher_background.png` | 108dp | `android-background.svg` |
| Android | `mipmap-*/ic_launcher_foreground.png` | 108dp | `android-foreground.svg` |
| Android | `mipmap-*/ic_launcher_monochrome.png` | 108dp | `android-monochrome.svg` |
| Android | `mipmap-*/ic_launcher.png`, `ic_launcher_round.png` | 48dp | background and foreground, middle 72dp |
| Android | `drawable-*/ic_notification.png` | 24dp | `notification.svg` |
| Play | `tool/app_icon/store/play-icon-512.png` | 512 | background and foreground, middle 72dp |

## Success criteria

- **SC-001**: `test/platform/app_icon_test.dart` passes: every file in the table exists at its size, iOS images have no alpha, and the adaptive XML and notification setting point at them.
- **SC-002**: At the device check, the icon is recognisable at 29pt on iPhone and 48dp on Android, in light, dark, tinted and themed.

## Out of scope

- Letting the person pick N1b in the app. Alternate icons need a Settings row and native code on both platforms; that would be a new spec.
- An Icon Composer (`.icon`) file with Liquid Glass layers. The asset catalog images work on every iOS version the app supports; a layered file can replace them later from the same masters.
- Android vector drawables for the launcher layers. The layers use gradients and a shadow, so PNGs render them exactly.

## Open questions

None.
