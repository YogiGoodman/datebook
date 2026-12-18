# Releasing

How to build Datebook for testers and the stores (spec 015). Keys and passwords never go in the repository (FR-001).

## Version numbers

`version:` in `pubspec.yaml` is `MAJOR.MINOR.PATCH+BUILD` (FR-002). Raise BUILD for every upload to TestFlight or Play, even a test one, because both stores refuse a build number they have seen. Tag each release on `main` as `vMAJOR.MINOR.PATCH`.

## A test APK for friends (Android)

```sh
flutter build apk --release
```

Send `build/app/outputs/flutter-apk/app-release.apk`. Your friend taps it and allows installing from the app they opened it in.

Without `android/key.properties` this APK is signed with the debug key. Android won't update it with a Play Store build later, because the signatures differ. Before switching to the Play version, your friend exports a Datebook file (Settings › Export), uninstalls, installs from Play and imports it.

## Android: the upload key (once)

Play keeps the key that signs the app for users (Play App Signing, the default for new apps). You keep only an upload key, which Google can reset if you lose it.

1. On your Mac, outside the repository:

   ```sh
   keytool -genkey -v -keystore ~/keys/datebook-upload.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Save the two passwords in your password manager, and back up the `.jks` file there too.
3. Create `android/key.properties`. Git ignores it, along with every `.jks` and `.keystore` file:

   ```properties
   storePassword=…
   keyPassword=…
   keyAlias=upload
   storeFile=/Users/<you>/keys/datebook-upload.jks
   ```

With that file in place, every release build is signed with the upload key. Without it, release builds fall back to the debug key.

## Android: a build for Play

```sh
flutter build appbundle --release
```

In Play Console, upload `build/app/outputs/bundle/release/app-release.aab` to **Testing › Internal testing**. Testers there (up to 100, added by email) get the build within minutes. A new personal account also needs a closed test with 12 testers for 14 days before going to production (spec 015 story 3.2).

## iOS: TestFlight

1. Join the Apple Developer Program, and in App Store Connect create the app with the bundle ID `com.smallhourscraft.datebook`.
2. In Xcode (`open ios/Runner.xcworkspace`), choose your team under **Runner › Signing & Capabilities**.
3. Run `flutter build ipa --release`, then upload `build/ios/ipa/*.ipa` with the Transporter app, or archive from Xcode (**Product › Archive › Distribute App**).
4. The build appears in TestFlight after processing. Testers on your team can install it at once. Testers outside it need Apple's beta review first.

The app declares no tracking and no collected data in `ios/Runner/PrivacyInfo.xcprivacy`, and no encryption of its own in `Info.plist`, so an upload asks neither. If Apple emails about a missing required-reason API (ITMS-91053), add the reason it names to the privacy manifest.
