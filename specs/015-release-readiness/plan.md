# 015. Release readiness: plan

**Spec:** [spec.md](spec.md)

## Approach

Release readiness is mostly configuration, and the stores' own forms, rather than app code. It lands in small pull requests, in the order the owner needs them to share the app: first what the App Store checks on upload (story 2.2 and export compliance), then Android release signing (FR-001), then the listing text and privacy answers (story 2.1, FR-003) as documents the owner pastes into App Store Connect and Play Console. Story 1 is done by specs 017 (icons) and 005 (launch screen), and story 3 is the owner's device pass.

**Privacy manifest (story 2.2).** `ios/Runner/PrivacyInfo.xcprivacy` declares no tracking, no tracking domains and no collected data (C2, D79). Each plugin that touches a required-reason API ships its own manifest (app_settings, device_calendar_plus, flutter_contacts, flutter_local_notifications, flutter_timezone, image_picker, package_info_plus, share_plus and url_launcher do), and so does the Flutter engine. The app's own manifest covers what has none: SQLite, compiled into the app by `sqlite3` for drift, reads file timestamps in the app's container (`C617.1`), and `file_picker` reads the files the person picks (`3B52.1`). Nothing reads boot time, disk space or the active keyboards.

**Export compliance.** Datebook uses no encryption of its own (`.datebook` files are plain zips, C2), so `ITSAppUsesNonExemptEncryption` is false in `Info.plist`, and App Store Connect stops asking at every upload.

**Android signing (FR-001).** `android/app/build.gradle.kts` reads `android/key.properties` (already git-ignored, with `*.jks`) when it exists and signs release builds with that upload key; without it, release builds keep the debug key, so `flutter run --release` and the APK for friends still work. The owner creates the key on their own Mac; the steps go in `docs/release.md`.

## Files

| File | Layer | What it holds |
|---|---|---|
| `ios/Runner/PrivacyInfo.xcprivacy` | platform | No tracking, no data collected, file timestamps (`C617.1`, `3B52.1`) |
| `ios/Runner.xcodeproj/project.pbxproj` | platform | The manifest as a Runner resource |
| `ios/Runner/Info.plist` | platform | `ITSAppUsesNonExemptEncryption` false |
| `android/app/build.gradle.kts` | platform | The release signing config from `key.properties` |
| `docs/release.md` | docs | Making the upload key, building, uploading, version numbers (FR-001, FR-002) |
| `docs/release/listing.md` | docs | Store text and privacy answers to paste (story 2.1, FR-003) |

## Decisions

- **The debug key stays the fallback.** Without `key.properties`, a release build is signed with the debug key, so the owner can still build an APK for friends today. Such an APK can't be updated by the Play version later (a different signature), so friends export a backup first; `docs/release.md` says so.
- **Play App Signing.** Google keeps the app signing key and the owner keeps only the upload key, which Google can reset if it is lost. This is Play's default for new apps.
- **Google Play account type** stays `[NEEDS CLARIFICATION]` in story 3.2 until the owner picks a personal or organisation account.

## Test plan

| Requirement or scenario | Check | Where |
|---|---|---|
| Story 2.2 | The manifest is valid XML with the keys above and is in Runner's resources | `test/release/privacy_manifest_test.dart` |
| Export compliance | `Info.plist` has `ITSAppUsesNonExemptEncryption` false | same file |
| FR-001 | `flutter build appbundle` signs with the upload key when `key.properties` exists, and `android/.gitignore` keeps the key and its properties out | The owner's first upload |
| Story 2.1, FR-003 | The forms say no data collected; the listing leads with the deck, "Nothing leaves your phone" and the digest | The owner's submission |

## Risks

- **A missing reason code.** App Store Connect emails ITMS-91053 after an upload if an API is used without a reason. We'd add the code it names; it doesn't block TestFlight.
- **A lost upload key.** Play can reset it; `docs/release.md` says to keep it in a password manager.
