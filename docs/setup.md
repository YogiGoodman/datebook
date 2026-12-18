# Setup

From a fresh clone to the app running on a phone. If a step here doesn't work, that's a bug in this page: fix it in the same pull request as whatever you learned, and add the symptom to [troubleshooting](#troubleshooting).

## What you need

| Tool | Version | Why |
|---|---|---|
| macOS | A version the pinned Xcode supports | iOS builds need a Mac. Android-only work runs on Linux or Windows too |
| Flutter | Exactly the version in `pubspec.yaml` under `environment.flutter` (currently 3.50.3, stable) | One version for everyone and for CI ([A11](architecture/decisions.md#a11-the-flutter-version-is-pinned-in-pubspecyaml)) |
| Xcode | The version `flutter doctor` asks for, with the iOS simulator | iOS and iPad builds |
| CocoaPods | The version `flutter doctor` asks for | iOS plugins |
| Android Studio | Current stable, with the Android SDK, SDK Platform 37, platform tools and an emulator | Android builds; it bundles the JDK Gradle uses |
| VS Code | Current, with the Dart and Flutter extensions | Recommended editor; Android Studio also works |

Install Flutter from the [official install guide](https://docs.flutter.dev/get-started/install), then switch to the pinned version. Either check out the tag in your Flutter folder (`git -C "$(dirname "$(dirname "$(which flutter)")")" checkout 3.50.3`) or use [FVM](https://fvm.app) (`fvm use 3.50.3`, then prefix commands with `fvm`).

Run `flutter doctor` until every check you need passes.

## First run

```sh
git clone https://github.com/YogiGoodman/datebook.git
cd datebook
flutter pub get                                              # packages, and generates localisations
dart run build_runner build                                 # freezed and drift code
flutter test                                                 # should be all green
flutter run                                                  # picks a connected device or simulator
```

Never run `flutter create .` in this repository. The `android/` and `ios/` folders carry changes the template doesn't have (`compileSdk` 37, desugaring, the notification receivers, the iOS notification delegate), and the command would overwrite or duplicate them.

Generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/generated/`) are not in git ([A10](architecture/decisions.md#a10-generated-code-is-git-ignored)). Run the `build_runner` line again after you change a freezed model or a drift table, or leave `dart run build_runner watch` running while you work. Localisations regenerate on `flutter pub get` and on every build.

## Before you push

The same checks continuous integration runs:

```sh
dart format --output=none --set-exit-if-changed lib test testing integration_test
flutter analyze
flutter test
TZ=Pacific/Kiritimati flutter test   # CI also runs UTC and America/Los_Angeles
```

Tests in `integration_test/` need a running device or simulator: `flutter test integration_test -d <device>`, where `<device>` is a name or id from `flutter devices`, such as `-d iPhone` or `-d emulator-5554`. Ids from `flutter emulators` (such as `apple_ios_simulator`) only launch an emulator; start it with `flutter emulators --launch <id>` first. The reminders test asks for notification permission the first time: tap Allow on the device. If you tapped Don't Allow earlier, turn notifications on for Datebook in Settings, or delete the app and run again.

## After every merge

`tool/check.sh` brings your clone up to date and runs everything: it pulls `main`, gets packages, regenerates code, runs the CI checks, then the device tests on the iOS simulator and the Android emulator, starting either one if it isn't running.

```sh
tool/check.sh                 # everything, about five minutes
tool/check.sh --no-devices    # only the CI checks
tool/check.sh --ios           # CI checks and the iOS simulator
tool/check.sh --android       # CI checks and the Android emulator
flutter run                   # then look at the app; pick the simulator or emulator
```

For iOS it uses a booted iPhone simulator, booting the first available one if none is, and never a connected iPhone; for Android it uses `emulator-5554`. Set `IOS_DEVICE`, `ANDROID_DEVICE` or `ANDROID_EMULATOR` (an id from `flutter emulators`) to use others. It stops at the first failure, so the last lines show what broke. On a Mac it skips the golden tests, which only match on Linux; CI runs them on every pull request.

## Running on your own devices

- **iPhone or iPad.** The first time:
  1. Connect it by cable, unlock it and tap **Trust** on the prompt.
  2. Run `flutter build ios --config-only`, then open `ios/Runner.xcworkspace` in Xcode (the workspace, not `Runner.xcodeproj`, which leaves out the plugins) and pick your team under Signing & Capabilities. A free personal team works for your own phone.
  3. On the phone, turn on **Settings › Privacy & Security › Developer Mode** (it shows once Xcode has seen the phone) and restart when asked.
  4. Run `flutter run -d <device>`. With a free team, the first launch is refused until you trust yourself in **Settings › General › VPN & Device Management**.

  For device checks, use `flutter run --release -d <device>`: a debug build only starts while attached to `flutter run`, and its animations aren't representative.
- **Android phone.** Turn on developer options and USB debugging, then `flutter run -d <device>`. GrapheneOS works like any Android phone.
- **Mac.** Runs the iPad app ("Designed for iPad") from Xcode's run destination list. There is no separate macOS target.

Permission strings shown by the system live in `ios/Runner/Info.plist`. Today there is one, `NSPhotoLibraryUsageDescription`, which App Store review requires for the photo picker even though Datebook never asks for library access ([A21](architecture/decisions.md#a21-image_picker-for-peoples-photos)). Android's photo picker needs no permission.

`flutter devices` lists what's connected.

Before a spec is marked done, run the [device checks](guides/device-checks.md) on an iPhone and an Android phone.

To build for testers or the stores, an APK for friends, a Play bundle or a TestFlight upload, see [releasing](release.md).

## Changing the database

1. Edit the tables in `lib/data/database/tables/` and bump `schemaVersion` in `app_database.dart`.
2. `dart run drift_dev make-migrations`
3. Write the step migration. `test/data/database/default/migration_test.dart` already migrates between every pair of versions; add a data test there, as [the data model](architecture/data-model.md#migrations) describes.

## Adding a string

1. Add the message to `lib/l10n/app_en.arb` with a `@description` for translators.
2. `flutter gen-l10n` (or any build) regenerates `AppLocalizations`.
3. Use it as `AppLocalizations.of(context).yourKey`.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Target of URI hasn't been generated` or missing `*.g.dart` | Run the `build_runner` command above |
| `The getter '...' isn't defined for the type 'AppLocalizations'` after pulling or switching branches | The ARB file gained keys but `lib/l10n/generated/` is stale. Run `flutter pub get` (or `flutter gen-l10n`); `tool/check.sh` does this for you. In VS Code, run **Flutter: Get Packages** if the errors stay |
| `Removed option: --delete-conflicting-outputs` | Drop the flag; current build_runner removed it |
| `The current Flutter SDK version is ... but ... is required` | Switch to the version pinned in `pubspec.yaml` |
| iOS build fails after changing plugins | `cd ios && pod install --repo-update`, then rebuild |
| Golden tests fail only on your Mac | Goldens are generated on Linux in CI and text renders a few pixels differently on macOS. Run `flutter test --exclude-tags golden` (`tool/check.sh` does this for you) and check the image diff in the pull request instead of updating them locally |
| `requires ... to compile against version 37` | Install SDK Platform 37 in Android Studio's SDK Manager; `compileSdk` is 37 because of flutter_local_notifications ([A7](architecture/decisions.md#a7-flutter_local_notifications-with-inexact-alarms)) |
| Xcode: "Failed Registering Bundle Identifier … is not available", or "Missing Private Key" on a certificate | Another Apple ID on this Mac (often a personal team) holds the ID or made the certificate. In Xcode › Settings › Accounts, remove the other Apple ID, revoke the certificate under **Manage Certificates** and add a new Apple Development one, then pick the paid team (not "Personal Team") under **Runner › Signing & Capabilities**. The bundle ID is `com.smallhourscraft.datebook` ([A16](architecture/decisions.md#a16-app-identifiers)) |
| `No supported devices found with name or id matching ...` | Use a name or id from `flutter devices`, not from `flutter emulators` |
| The reminders integration test finds nothing pending on iOS | Notifications were never allowed: tap Allow on the prompt, or delete Datebook from the simulator if Don't Allow was tapped, then run again |
| Xcode can't find plugin modules | You opened `Runner.xcodeproj`; open `ios/Runner.xcworkspace` instead |
| "Developer Mode disabled" or the phone isn't listed in `flutter devices` | Turn on Developer Mode in Settings › Privacy & Security on the phone, restart it, unlock it and trust the Mac |
| "Untrusted Developer" or the app won't open the first time | Trust your team in Settings › General › VPN & Device Management on the phone |
| The app on the iPhone closes or won't start once the cable is out | It's a debug build; run `flutter run --release -d <device>` |
| Notifications never appear on Android | Notifications are off until the app asks after your first card; check the app's notification settings |
| `tool/check.sh --ios` stops with `FileSystemException: writeFrom failed ... Broken pipe` from `flutter devices` | Fixed in `tool/check.sh`: it read `flutter devices` through `grep -q`, which closes the pipe early. Pull `main` |
| `Unable to find application named 'Simulator'` | Fixed in `tool/check.sh`, which opens Simulator by its path in Xcode. To open it yourself: `open -a "$(xcode-select -p)/Applications/Simulator.app"` |
| `xcrun: error: unable to find utility "simctl"` | The command line tools point at the stand-alone tools, not Xcode: run `sudo xcode-select -s /Applications/Xcode.app` |
| `No iPhone simulator` from `tool/check.sh` | Add one in Xcode under Window › Devices and Simulators, or install an iOS runtime in Xcode › Settings › Components |
