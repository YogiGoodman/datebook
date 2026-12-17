# 017. App icon: plan

## Files

| Path | What |
|---|---|
| `tool/app_icon/n4a/*.svg`, `tool/app_icon/n1b/*.svg` | The masters: `ios-light`, `ios-dark`, `ios-tinted`, `android-background`, `android-foreground`, `android-monochrome` |
| `tool/app_icon/notification.svg` | The 24dp notification silhouette, shared by both icons |
| `tool/app_icon/generate.sh` | Renders the masters with `rsvg-convert` and flattens or masks them with ImageMagick |
| `tool/app_icon/store/play-icon-512.png` | Generated Google Play icon |
| `ios/Runner/Assets.xcassets/AppIcon.appiconset/` | Three 1024 images and a `Contents.json` with `luminosity` appearances; replaces the 15 Flutter template sizes |
| `android/app/src/main/res/mipmap-anydpi-v26/` | Adaptive icon XML |
| `android/app/src/main/res/mipmap-*/`, `drawable-*/` | Generated PNGs |
| `android/app/src/main/res/raw/keep.xml` | Keeps `ic_notification` in release builds |
| `android/app/src/main/AndroidManifest.xml` | Adds `android:roundIcon` |
| `lib/data/services/notifications/notification_service_local.dart` | Small icon `@drawable/ic_notification` |
| `test/platform/app_icon_test.dart` | Checks every scenario that a file can show |

## Decisions

- **Single-size iOS catalog.** Xcode 14 and later build every size from one 1024 image, and Xcode 16 adds dark and tinted appearances to the same set. Older iOS versions show the default image.
- **PNG adaptive layers, not vector drawables.** VectorDrawable can't draw a drop shadow and is fussy with gradients; PNGs at five densities match the master exactly.
- **Adaptive foreground scale 0.64.** At this scale the book, rings and tabs fit inside the 66dp safe zone, so no launcher mask clips them.
- **No new package.** The generator uses command-line tools a contributor installs once (`brew install librsvg imagemagick`); the app gains nothing.

## Test plan

| Scenario | Test |
|---|---|
| S1.1 to S1.3 | `app_icon_test.dart`: three 1024 images, one per appearance, no alpha. Device check for the look |
| S2.1 to S2.3 | `app_icon_test.dart`: adaptive XML names all three layers; every density has the layers and legacy icons. Device check with masks and Themed icons |
| S3.1 | `app_icon_test.dart`: 24dp silhouettes with alpha, the plugin uses them, the keep rule exists. Device check of a test notification |
