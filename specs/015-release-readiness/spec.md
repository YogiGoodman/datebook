# 015. Release readiness

**Status:** Planned; in progress · **Milestone:** M6 · **Depends on:** every spec before it

Everything between a working app and one in the App Store and Google Play: icons, launch screen, signing, privacy labels, store listings and the device test pass ([pre-build review](../../docs/reference/pre-build-review.md), D36, D79).

## User stories

### Story 1: It looks finished (P1)

**Acceptance scenarios**

1. **Given** a fresh install, **when** launched, **then** the launch screen is a plain background matching Coming up, with no flash (D36).
2. **Given** the home screen, **when** viewed, **then** the app icon has light, dark and tinted variants on iOS and an adaptive and monochrome icon on Android.
3. **Given** an Android notification, **when** shown, **then** its small icon is a white silhouette, not a square.

### Story 2: It's private on paper too (P1)

**Acceptance scenarios**

1. **Given** App Store Connect and Play Console, **when** the privacy forms are filled, **then** both say no data is collected (D79, C2).
2. **Given** the iOS privacy manifest, **when** built, **then** it declares the required-reason APIs the app and its packages use and no tracking.

### Story 3: It's tested on real devices (P1)

**Acceptance scenarios**

1. **Given** a release candidate, **when** the [known UX traps](../../docs/reference/ux-decision-log.md#known-ux-traps), the screen checklist and the date and time device checklist are run on an iPhone, an iPad and an Android phone, **then** every item passes.
2. **Given** Google Play's rule for new personal accounts, **when** publishing, **then** a closed test with at least 12 testers has run for 14 days from the first stable build [NEEDS CLARIFICATION: organisation or personal account, depending on the D-U-N-S number].

## Requirements

- **FR-001**: Release builds MUST be signed with keys kept out of the repository; signing steps are documented in `docs/release.md`.
- **FR-002**: Version numbers MUST follow `MAJOR.MINOR.PATCH+BUILD` in `pubspec.yaml`, with a git tag per release.
- **FR-003**: Store listings MUST lead with the deck, "Nothing leaves your phone" and the calm digest ([pre-build review](../../docs/reference/pre-build-review.md)).
