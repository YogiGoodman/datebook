# Datebook: pre-build review

> **Reference document.** Written before the build, while the app was called Keepsake, and kept as the source the specs cite. Where it disagrees with `docs/constitution.md`, `docs/architecture/` or an accepted spec, those win. Change it only to fix a fact, in its own commit.

2026-12-09 · @Yogi

## Verdict

Datebook is buildable as planned and the card-stack design is distinctive, but six issues would block launch or hurt it badly if left until development. None of them needs the concept changed; all of them need a decision before the first sprint.

1.  **The card geometry is fixed, and it does not fit every phone.** The card is 334 × 557pt starting 140pt down. That needs a 390pt-wide, 697pt-tall area before the bottom bar, so it overflows an iPhone SE (375 × 667pt) and a 360 × 640dp Android phone. Android 16 also forces tablets and foldables to run the app full-screen in any orientation.

2.  **The deck does not scale past about 30 people.** There is no search, and the page dots stop working beyond about seven. With 150 contacts, finding one person takes up to 150 swipes.

3.  **Notifications must be precomputed.** iOS keeps at most 64 pending local notifications per app. Android denies exact alarms by default. The digest text has to be written at scheduling time and rescheduled after every edit.

4.  **Data loss on a new phone.** With no sync, everything depends on the database sitting in a location the OS backs up, and on export being easy.

5.  **Lead time in the monthly digest.** A digest sent on the 1st gives no warning for birthdays on the 1st to 3rd, which undermines the product promise.

6.  **Google Play's testing gate.** A personal developer account must run a 12-tester, 14-day closed test before production. That adds 3 to 4 weeks unless an organisation account is used.

The colour system is strong: card text measures 9.4 to 10.8:1. Three surfaces are too faint, though: the segmented-control track, the end card's button, and the white initials on the peach and butter face spheres. Haptics are well judged and need only small platform-specific mapping.

## Decisions

Twelve open questions were settled on 10 December 2026. Where a decision differs from a recommendation below, the decision wins.

| Topic                 | Decision                                                                                                                              |
|-----------------------|---------------------------------------------------------------------------------------------------------------------------------------|
| Reminders             | Digest 7 days before each month starts, covering that month. Optional "day before" nudge per person, off by default.                  |
| Backup                | Database stored where iCloud device backup and Android Auto Backup include it, plus a manual Export in Settings. No export reminders. |
| Cards                 | One card per occasion. An anniversary is one shared card naming both people. A person with two dates gets two labelled cards.         |
| 29 February           | Shown on 28 February in non-leap years.                                                                                               |
| Finding people        | Pull-down search, a month jump from the counter, and a "3 of 48" counter in place of the dots beyond 7 cards.                         |
| Tablets and foldables | The same deck centred at a capped width, in any orientation.                                                                          |
| Widgets               | Ship in v1 on iOS and Android.                                                                                                        |
| Google Play account   | Organisation account if a free D-U-N-S number can be obtained in time; otherwise a personal account with an early closed test.        |
| Business model        | Free at launch; a single one-off in-app unlock later.                                                                                 |
| Crash reports         | App Store Connect and Play Console only. No SDK, so both privacy labels stay "Data Not Collected".                                    |
| Riffle haptic         | One soft tap when the first card lands, on both platforms.                                                                            |
| iOS 26 look           | Datebook's own visual language on both platforms; native UI only for system sheets and prompts.                                       |

## Technical architecture

Flutter, a local SQLite database through drift, and no server is the right stack for a private, offline app. The risks sit where Flutter meets the operating system: notifications, widgets, contacts, back navigation and system UI.

| Area                     | Risk                                                                                                                                                                                                           | What to do                                                                                                                                                                                                                |
|--------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Notifications, iOS       | iOS holds at most 64 pending local notifications per app. A scheduled notification's text is fixed when it is scheduled, and background refresh is not guaranteed to run.                                      | Schedule the next 12 monthly digests with their text written out in full. Reschedule them all after every add, edit, delete or import, and on every launch. Treat background refresh as a bonus.                          |
| Notifications, Android   | POST_NOTIFICATIONS is a runtime permission on Android 13 and later. Since Android 14, SCHEDULE_EXACT_ALARM is denied by default, and USE_EXACT_ALARM is meant for calendar and alarm-clock apps.               | Use inexact scheduling: a digest does not need to arrive at an exact minute. Reschedule after a reboot, a time change or a time-zone change. Test on Samsung and Xiaomi devices, whose battery savers delay alarms.       |
| Date engine              | Birthdays are calendar dates, not moments in time. 29 February, a missing year and travel across time zones all break naive DateTime maths.                                                                    | Store each occasion as year (optional), month and day. Compute the next date in the device's local calendar. Write down the 29 February rule (28 Feb or 1 Mar) as a decision. Never show an age when the year is unknown. |
| Home-screen widgets      | Flutter cannot draw widgets: they must be SwiftUI (WidgetKit) and Android Glance or RemoteViews. If the app holds a SQLite lock in a shared App Group container while iOS suspends it, iOS terminates the app. | Keep the database in the app's own container. After each change, the app writes a small read-only snapshot (the next 10 occasions) for the widget. Budget the widgets as native work, roughly a sprint per platform.      |
| Contacts                 | iOS 18 added limited contact access. Its Contact Access Button is SwiftUI-only. Android needs READ_CONTACTS for a bulk import.                                                                                 | For adding one person, use the system contact picker. It needs no permission on iOS and none for a single pick on Android. Ask for full access only for "Import all birthdays", and handle the limited and denied states. |
| Back navigation, Android | For apps targeting API 36 on Android 16, predictive back is on by default. onBackPressed is no longer called and KEYCODE_BACK is not sent.                                                                     | Handle back only through Flutter's PopScope and route APIs. Drive the card-detail close animation from the back gesture's progress. Test gesture and 3-button navigation separately.                                      |
| Edge-to-edge, Android    | Apps targeting API 36 can no longer opt out of edge-to-edge.                                                                                                                                                   | Lay out the bottom bar and segmented control from the system insets. The mockup's fixed offsets must become inset-aware.                                                                                                  |
| iOS 26 look              | Flutter's Cupertino widgets do not draw Liquid Glass. Packages that do use native platform views, which add cost and third-party code.                                                                         | Keep Datebook's own visual language everywhere, as Monzo does. Use native UI only where the system supplies it anyway: share sheet, document picker, permission prompts. Avoid half-glass imitations.                     |
| Import and export        | JSON with no version field cannot be migrated later. Re-importing the same file duplicates people.                                                                                                             | Add `formatVersion`, stable UUIDs and an import that updates on matching id and skips duplicates. Register the file type (iOS UTType, Android MIME filter) so a .datebook file opens the app.                             |
| Dependencies             | Using a licensed package is not copying code, but the "nothing copied" rule needs a paper trail.                                                                                                               | Prefer packages published by the Flutter and Dart teams. Keep a licence register (MIT, BSD and Apache only) and ship the generated licence page.                                                                          |

## Scalability

The data layer scales easily; the interaction model does not. SQLite handles tens of thousands of rows with no effort, and the next-date calculation is trivial in memory. The pressure points are the deck's length and the cost of drawing many 3D-transformed cards in one frame.

- **Deck length.** Coming up shows everyone in the next 12 months, so the deck is the whole address book. Realistic sizes are 50 to 300 people. One swipe per card makes person 40 forty swipes away.

  - Add search: a pull-down on the stack, or a search button in the bottom bar.

  - Add a month jump, such as a scrub strip of month initials, or tapping the counter to pick a month.

  - Replace the dots with a "3 of 48" counter once there are more than 7 cards. Dots are a page indicator for small, fixed sets.

- **Rendering.** Build only the visible window with PageView.builder: the current card, two ahead and two in the seen pile. Everything else is off-screen and must not be built.

- **Riffle at scale.** The step formula keeps the riffle under half a second, but with 200 dealt cards it would animate 200 layers in a few frames. Riffle only the last 8 cards visually, then jump to card 1 under them. It looks identical and costs the same at any length.

- **Photos.** If contact photos are imported, decode them at twice their display size and cache them. Full-resolution photos in face grids are the most likely cause of memory pressure.

- **Circles.** Many circles reuse the same deck and need the same counter and search. A person in many circles needs a compact mark: show one circle chip and "+2".

- **Text growth.** German and Finnish run about 30% longer than English. The name at 34pt on a fixed card must shrink to fit or wrap to two lines, never truncate silently.

## UX journeys and usability

The five mocked journeys hang together: first launch, home, new card, circles and settings. Paging, going back, the end of the stack and circle versus person are now all taught or signposted. The gaps are journeys that are not drawn yet and layouts that assume one phone size.

**Journeys missing from the mockup**

- **Find a specific person.** This is the most common task after the first week, and it has no path except swiping. Add search (see Scalability).

- **Fill in missing birthdays after import.** Most address-book entries have no birthday, so after an import the deck can be nearly empty. A quick "Add birthdays" pass is needed: a list of names, each with one date field. It is the app's real value moment.

- **Shared anniversaries.** An anniversary belongs to two people. In the current model an occasion belongs to one person, so a couple shows as two cards, or one partner is left out. Link occasions to people through a join table and show one card, "Sam & Leah".

- **Someone who has died.** A memorial date must never read "Turns 80". Add an "In memory" occasion type: no age, softer copy, and no celebratory treatment.

- **Several occasions for one person.** Decide whether a person with a birthday and an anniversary appears as two cards (one per occasion, labelled) or one. Two cards is simpler and fits a date-ordered deck.

**Layout and input**

- **Fixed geometry.** The card's 334pt width plus two 28pt margins needs 390pt. On a 375pt-wide iPhone SE or mini, the card must shrink. Derive the card from the safe area: width = screen − 2 × margin, height = space between the segmented control and the bottom bar, with content laid out to the card rather than at fixed offsets.

- **Large text.** At the largest accessibility text sizes, the 34pt name, date and "Turns 60" will not fit a fixed card. Let the card's content scroll, or switch to a stacked text layout at accessibility sizes. Do not clamp the size.

- **Tablets and foldables.** Android 16 makes the app resizable and rotatable on screens 600dp and wider. iPhone apps also run on iPad, where reviewers may test them. Design a landscape and wide layout: the card centred at a maximum width, the piles either side.

- **Right-to-left languages.** In Arabic and Hebrew the stack should mirror. The seen pile goes to the right, the swipe direction flips and the riffle turns about the right edge.

- **Gesture conflicts.** On Android with gesture navigation, a horizontal swipe that starts at the screen edge is the system Back. Start the drag region inside the card's margins and accept that edge swipes go back.

**Learnability and safety**

- Keep a permanent position cue ("3 of 48") after the first-run nudge has been seen. It answers "where am I?" without a gesture.

- Every action in the hold menu (Edit, Add to circle, Share, Delete) is also on the detail view. Keep it that way: a hold menu is a shortcut, not the only route.

- Delete currently asks for confirmation. Also offer Undo for about 5 seconds after deleting, so that a mistaken confirm can be reversed.

- **Screen readers.** Expose the stack as one adjustable element: swipe up or down moves between cards, and each card reads "Mum, birthday, today, turns 60, Family, 1 of 6". Give custom actions for Open, Edit and Delete. The closing card should read as a button, "Back to today".

## Colour and accessibility

Card text passes WCAG AAA in both themes. Four surfaces fall short: the initials on the face spheres, the segmented-control track, the closing card's button, and card edges under Increase Contrast. The ratios below are measured from the palette in the design code (WCAG 2.x formula).

| Colour | Name on card, light | Secondary text (75%), light | Name on card, dark | White initial on sphere, under the letter |
|--------|---------------------|-----------------------------|--------------------|-------------------------------------------|
| Peach  | 9.5:1               | 5.0:1                       | 8.8:1              | 2.7:1                                     |
| Butter | 10.4:1              | 5.2:1                       | 8.8:1              | 2.6:1                                     |
| Sage   | 9.4:1               | 4.9:1                       | 9.4:1              | 3.0:1                                     |
| Mint   | 10.1:1              | 5.2:1                       | 9.0:1              | 3.1:1                                     |
| Sky    | 9.5:1               | 5.0:1                       | 9.3:1              | 3.1:1                                     |
| Lilac  | 10.8:1              | 5.6:1                       | 10.0:1             | 3.8:1                                     |
| Rose   | 10.6:1              | 5.6:1                       | 9.5:1              | 3.4:1                                     |

Pass marks: 4.5:1 for body text, 3:1 for large text (the 72pt initials count as large) and for non-text UI.

1.  **Face-sphere initials.** The sphere's highlight sits just above the letter, so peach (2.7:1) and butter (2.6:1) fail even the 3:1 large-text mark, and sage is borderline. Darken the sphere's light stop for those three, or move the highlight off the letter. Target 3:1 or better for every colour.

2.  **Segmented-control track.** White at 86% on the \#F5F4F0 page is 1.08:1, so in light mode the control's outline all but disappears. Use a darker track, about 6% black, so the selected thumb reads as a raised segment.

3.  **Closing card.** The card is 1.05:1 against the page, its hairline 1.19:1 and the "Back to today" button fill 1.12:1. The quiet look was intended, and the label text still identifies the button. Raise the button fill to about 10%. Under iOS Increase Contrast or Android high-contrast text, switch it to a solid primary button.

4.  **Card edges.** Coloured cards are 1.18 to 1.31:1 against the light page. The shape carries them for most people. Under Increase Contrast, add a 1px edge at 3:1 or more.

5.  **Colour is never the only cue.** Circle marks carry a text label, which is correct. Keep circle colours out of any place where they are the only way to tell two things apart: peach and rose, and sky and lilac, are close for people with red-green colour blindness. Check with a colour-blindness simulator before freezing the palette.

6.  **Dark mode.** Pure black behind dark cards (1.65 to 2.05:1) is fine. Test fast riffles on OLED phones for dark-pixel smearing; if it shows, lift the page to about \#0A0A0B.

## Haptics

The haptic plan is restrained: one soft tap when the riffle lands and none per card. That is right. What remains is mapping each moment to the right system feedback on each platform, and making it land on the right frame.

| Moment                                | iOS                         | Android                                            | Note                                                                                                             |
|---------------------------------------|-----------------------------|----------------------------------------------------|------------------------------------------------------------------------------------------------------------------|
| A card settles after a swipe          | Selection feedback          | Segment tick (Android 14+), clock tick before that | The lightest feedback there is; it confirms a page change, as a picker does.                                     |
| Pulling past the last card            | Light impact, once per pull | Virtual-key or none                                | Fire when the drag passes the rubber-band threshold, not when the hand lets go.                                  |
| Riffle lands on the first card        | Soft impact                 | Confirm (Android 11+)                              | One tap only. No per-card ticks: cheap Android motors cannot play them cleanly, so iOS and Android would differ. |
| Card opens, circle opens, sheet opens | None                        | None                                               | The motion is feedback enough. Haptics on every transition dull the meaningful ones.                             |
| Delete confirmed                      | Warning notification        | Reject                                             | Pairs with the Undo toast.                                                                                       |

- **Timing.** Flutter's HapticFeedback calls do not prepare the iOS feedback generator in advance, so the first tap after idle can lag the frame it belongs to. For the riffle landing, a small native channel that prepares the generator when the riffle starts keeps it in sync.

- **Android hardware.** Quality ranges from crisp (Pixel, Galaxy S) to buzzy (budget phones). The system's "touch feedback" switch is respected automatically. Test on one budget device. If the motor has no amplitude control, drop the selection tick and keep only the landing.

- **Settings.** Both systems already let people turn haptics off. An in-app switch is optional; if one is added, it should only remove haptics, never add any.

- **Optional iOS extra.** A Core Haptics pattern of three to five fading ticks during the riffle would feel like a real flip book. Keep it iOS-only and off by default, so that the two platforms stay consistent unless you decide otherwise.

## Build, test and release

Plan 3 to 4 weeks from the first stable build to both stores. Most of that is Google Play's closed test, which can run while iOS goes through TestFlight.

**Toolchain baseline**

- Xcode 26 with the iOS 26 SDK, which App Store Connect requires for uploads.

- Android target and compile SDK 36. Every native library must be 16 KB page-aligned; check plugins that ship .so files, such as the bundled SQLite, in Android Studio's APK Analyzer.

- Flutter stable, pinned to one version in CI and upgraded deliberately.

**Testing**

- **Date engine.** Run tests over every day of 2024 to 2032 with leap years, a missing year, 29 February, DST changes and three time zones. This is where reminder apps get one-star reviews.

- **Stack motion.** pileOf and riffle are pure functions of position and time, so golden-image tests at fixed points (rel = 0, 0.5, 1, mid-riffle) catch visual regressions cheaply.

- **Notifications.** These cannot be unit-tested. Check the pending list on real devices after add, edit, delete, import, reboot and a time-zone change.

- **Accessibility.** Run iOS Accessibility Inspector and Android Accessibility Scanner on every screen. Walk each journey once with VoiceOver and once with TalkBack.

- **Migrations.** Test every drift schema step from each released version, with a real exported file as a fixture.

**Device matrix**

| Device                           | Why                                                              |
|----------------------------------|------------------------------------------------------------------|
| iPhone SE (3rd gen), 375 × 667pt | Smallest supported screen; checks the card geometry.             |
| Current iPhone Pro Max           | Largest phone; Dynamic Island and ProMotion at 120Hz.            |
| Any iPad                         | iPhone apps run there, and reviewers may test on one.            |
| Pixel (current a-series)         | Reference Android, predictive back, good haptics.                |
| Samsung Galaxy A-series          | The most common Android phone; battery saver and haptic quality. |
| Pixel Fold or Tablet emulator    | Android 16 large-screen rules.                                   |

**Release pipeline**

1.  CI builds signed iOS and Android builds on every merge to main: a macOS runner, an App Store Connect API key, and a Play upload key with Play App Signing.

2.  iOS goes to TestFlight internal testers the same day, and to external testers after a short beta review.

3.  Android goes to the internal track, then the closed track, where it must keep 12 or more opted-in testers for 14 continuous days if the account is a personal one.

4.  Crash reporting: rely on App Store Connect and Play Console crash reports, which need no SDK and keep the "no data collected" labels true. Adding a crash SDK changes both privacy labels.

5.  Submit both stores together. Use phased release on iOS and a staged rollout on Play, starting at 10%.

## App Store and Google Play submission

Nothing in the plan breaks a store rule. The likely rejections are process ones: the wrong preview footage, a vague permission prompt, a crowded category, and Google Play's testing gate.

**Apple App Store**

| Requirement                                                              | Risk to Datebook                                                                                                                 | Action                                                                                                                                                                                     |
|--------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Built with Xcode 26 and the iOS 26 SDK (since 28 April 2026)             | None if the toolchain is current                                                                                                 | Pin Xcode 26 in CI.                                                                                                                                                                        |
| App previews and screenshots show the app itself (guideline 2.3)         | The launch GIFs and MP4s are concept renders from the mockup, not screen recordings                                              | Record previews from the real build. Keep the renders for the website and pitch.                                                                                                           |
| Permissions explain their purpose and the app works without them (5.1.1) | Low: the denied-Contacts path exists                                                                                             | Write a specific purpose string, such as "Datebook reads birthdays from your contacts. Nothing leaves your phone." Ask for notifications only after the first person is added.             |
| Privacy manifest and nutrition label                                     | Each Flutter plugin that uses a required-reason API (for example, shared preferences using UserDefaults) needs a declared reason | Ship PrivacyInfo.xcprivacy with the app and confirm every plugin has its own. The label can honestly say "Data Not Collected".                                                             |
| Spam and minimum functionality (4.3, 4.2)                                | Birthday reminders are a crowded category                                                                                        | Lead review notes and screenshots with what is different: the deck, private by design, the monthly digest. Explain how to add a person in two taps, since review starts with an empty app. |
| Age-rating questions under the new system                                | A missed questionnaire blocks submission                                                                                         | Answer it in App Store Connect; expect 4+.                                                                                                                                                 |
| Runs on iPad (2.4.1)                                                     | A fixed-size phone layout can break in iPad compatibility mode                                                                   | Covered by the adaptive geometry fix.                                                                                                                                                      |
| Export compliance                                                        | None: no custom encryption                                                                                                       | Set ITSAppUsesNonExemptEncryption to NO in Info.plist.                                                                                                                                     |

**Google Play**

| Requirement                                                                                  | Risk to Datebook                                                                       | Action                                                                                  |
|----------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------|
| Target API 36 for new apps and updates (since 31 August 2026)                                | Brings in predictive back, enforced edge-to-edge and large-screen rules                | Covered in Technical architecture.                                                      |
| 16 KB memory pages for apps targeting Android 15+                                            | A plugin with old native libraries fails the check                                     | Check in Play Console's app bundle explorer before the first upload.                    |
| Closed test: 12 testers for 14 continuous days (personal accounts created after 13 Nov 2023) | Adds 3 to 4 weeks; a tester dropping out resets the clock                              | Recruit 15 to 20 testers, or register an organisation account (needs a D-U-N-S number). |
| Data safety form                                                                             | Contacts are read but stay on the device                                               | Declare that no data is collected or shared, and describe on-device processing.         |
| Exact-alarm permissions                                                                      | Declaring USE_EXACT_ALARM without being an alarm or calendar app draws a policy review | Declare neither exact-alarm permission.                                                 |
| Large screens                                                                                | Android 16 ignores portrait locks on screens 600dp and wider                           | Covered by the adaptive layout.                                                         |

**Name.** "Datebook" is a common word and probably already in use on both stores and in trademark registers. Run a store search and a UK and US trademark search before the name appears on icons and marketing.

## Product risks

The biggest product risk is the reminder promise itself: a monthly digest alone can let people miss the dates they installed the app to remember.

1.  **Digest timing.** Sent on the 1st, the digest gives no lead time for birthdays on the 1st to 3rd. By the 25th, the user may have forgotten. Send it about 7 days before the month starts, covering that month. Test one optional "day before" nudge per person, off by default, in the closed beta. It keeps the calm promise and protects the core job.

2.  **Losing everything on a new phone.** Local-only is a strength until a phone is lost. Make sure the database is in iOS Application Support (backed up by iCloud device backup, unlike Caches) and that Android Auto Backup includes it, with data-extraction rules for Android 12+. Keep Export in Settings as the manual safety net.

3.  **Empty after import.** Most contacts have no birthday saved. If the first deck shows three people, the app feels empty. The quick "Add birthdays" pass (UX journeys) is the activation step, and it decides retention.

4.  **Standing out.** The deck, the calm digest and privacy are the story. Lead store screenshots with the deck and "Nothing leaves your phone", not a feature list.

5.  **Measuring without analytics.** App Store Connect and Play Console report installs, retention and crashes for users who share data with Apple and Google, and need no SDK. Add an in-app "Send feedback" email link. That is enough for v1.

6.  **Business model.** Still open. If anything will be paid later, use in-app purchase with a Restore button (App Store 3.1.1). A one-off unlock fits a private, offline app better than a subscription.

7.  **v1 scope.** Two platforms, circles, import and export, and native widgets on both platforms is a lot for a first release. Widgets stay in v1 by decision, so budget about one sprint of native work per platform.

## Prioritised changes

Do the first six before development starts; they change the architecture plan, the UX guide or the mockup. The rest can be worked in during the build.

| \#  | Change                                                                                                                                                   | Lens             | Severity | Effort | Updates                   |
|-----|----------------------------------------------------------------------------------------------------------------------------------------------------------|------------------|----------|--------|---------------------------|
| 1   | Derive card geometry from the safe area; add compact, large-text, wide and RTL layouts                                                                   | UX, dev          | Blocker  | M      | UX guide D16, D55; mockup |
| 2   | Add search, a month jump and a "3 of 48" counter beyond 7 cards                                                                                          | UX, PM           | Blocker  | M      | UX guide; journey 2       |
| 3   | Precomputed 12-digest schedule; inexact alarms; reschedule on every change, reboot and time-zone change                                                  | Architecture     | Blocker  | S      | Architecture plan         |
| 4   | Send the digest 7 days before the month; optional day-before nudge, off by default                                                                       | PM               | High     | S      | UX guide; settings        |
| 5   | Database in a backed-up location; Android backup rules; manual Export in Settings                                                                        | Architecture, PM | High     | S      | Architecture plan         |
| 6   | Data model: occasion–people join for couples, "In memory" type, export formatVersion                                                                     | Architecture, UX | High     | S      | Architecture plan         |
| 7   | "Add birthdays" pass after contacts import                                                                                                               | UX, PM           | High     | M      | New journey               |
| 8   | Predictive-back-driven detail close; inset-aware bottom bar                                                                                              | Dev              | High     | S      | Architecture plan         |
| 9   | Fix sphere initials, segmented track and end-card button contrast; Increase Contrast variants                                                            | UX               | Medium   | S      | Palette, D06              |
| 10  | Apply now for a free D-U-N-S number (up to 30 days); if it is not ready, publish from a personal account and start the closed test with 15 to 20 testers | Release          | Medium   | S      | Release plan              |
| 11  | Screen-reader model for the stack (adjustable element, custom actions)                                                                                   | UX, dev          | Medium   | M      | UX guide                  |
| 12  | Contact picker for single adds; full access only for bulk import                                                                                         | Architecture     | Medium   | S      | Journey 1, 3              |
| 13  | Native haptic channel for the riffle landing; per-platform haptic map                                                                                    | Haptics          | Low      | S      | UX guide                  |
| 14  | Widget snapshot file; widgets ship in v1 on both platforms                                                                                               | Architecture, PM | Low      | M      | Architecture plan         |
| 15  | Record store previews from the real app; check the "Datebook" name                                                                                       | Release, PM      | Low      | S      | Launch checklist          |

Effort: S is up to 3 days, M is about 1 to 2 weeks.

## Sources

- [Apple: upcoming SDK minimum requirements](https://developer.apple.com/news/upcoming-requirements/)

- [Apple: limited contacts access (CNAuthorizationStatus.limited)](https://developer.apple.com/documentation/contacts/cnauthorizationstatus/limited)

- [Apple Developer Forums: 64 pending local notifications](https://developer.apple.com/forums/thread/811171)

- [Google Play: target API level requirements](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en)

- [Google Play: testing requirements for new personal accounts](https://support.google.com/googleplay/android-developer/answer/14151465)

- [Android Developers Blog: 16 KB page size requirement](https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html)

- [Android 16 behaviour changes (predictive back, edge-to-edge)](https://developer.android.com/about/versions/16/behavior-changes-16)

- [Android: app orientation and resizability on large screens](https://developer.android.com/develop/adaptive-apps/guides/app-orientation-aspect-ratio-resizability)

- [Android 14: exact alarms denied by default](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms)

- [Flutter on the latest iOS (Liquid Glass status)](https://docs.flutter.dev/platform-integration/ios/ios-latest)
