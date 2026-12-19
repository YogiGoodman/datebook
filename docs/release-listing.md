# Store listing and privacy answers

Text to paste into App Store Connect and Play Console (spec 015 story 2.1 and FR-003). It leads with the deck, "Nothing leaves your phone" and the calm monthly digest, and follows the [writing guide](standards/writing.md). Character counts are within each store's limits.

Before the name goes on a store, search both stores, and the UK and US trademark registers, for "Datebook" ([pre-build review](reference/pre-build-review.md)).

## App Store

Ready to paste into App Store Connect. The app record was created as "Datebook: Birthdays & Dates" (bundle `com.smallhourscraft.datebook`, version 1.0.0).

### App Information

**Name** (30): Datebook: Birthdays & Dates

**Subtitle** (30): Anniversary & memory reminders

Apple searches the name and subtitle as well as the keywords, so the keywords don't repeat "Datebook", "birthdays", "dates", "anniversary", "memory" or "reminders".

**Primary category**: Lifestyle

**Secondary category**: Productivity

**Content rights**: No, it doesn't contain, show or access third-party content.

**Age rating**: answer every question below "No" or "None". Apple then rates it 4+.

- In-app controls: Parental controls No; Age assurance No.
- Capabilities: Unrestricted web access No; User-generated content No (cards stay on the device and nobody else sees them); Social media No; Messaging and chat No (call and message hand off to the phone's own apps); Shared location No; Advertising No.
- Mature themes, Medical or wellness, Sexuality or nudity, Violence and Chance-based activities: None for every item.

### Version 1.0.0

**Promotional text** (170): Birthdays, anniversaries and days to remember as a deck of cards. One calm note a month says what's coming. No account, and nothing leaves your phone.

**Keywords** (100): birthday,bday,remembrance,remind,calendar,family,friends,private,offline,occasions,tracker,widget

**Description**:

> Datebook keeps the dates that matter to you: birthdays, anniversaries and days to remember the people you've lost.
>
> Each date is a card in a deck, the soonest on top. Swipe through what's coming, or open All dates to see every month at once. Group people into circles, such as Family or School, and open a circle to see just their dates.
>
> A week before each month, Datebook sends one quiet note saying what's coming, so you have time to plan, and a nudge the day before for the people you choose.
>
> Bring your dates in from a Datebook file, from Calendar or from Contacts, and take them out again as a Datebook file, vCard, iCalendar or a spreadsheet, whenever you like.
>
> Nothing leaves your phone. There's no account, no server, no ads and no tracking. Your dates are stored on the device and included in your phone's own backup.

**Support URL**: https://yogigoodman.github.io/datebook/support.html

**Marketing URL** (optional): https://yogigoodman.github.io/datebook/

**Copyright**: 2026 Small Hours Craft

**Screenshots**: real captures from the iOS Simulator with made-up names and no photographs (guideline 2.3). The same four screens on each size, in this order: the deck, All dates, the Family circle and one card.

- iPhone 6.9-inch, 1320 x 2868. App Store Connect also asks for the 6.3-inch set (1206 x 2622); upload the copies resized to that size, or let it scale the 6.9-inch set if it offers to.
- iPad 13-inch, 2064 x 2752, because the app runs on iPad.

**Devices**: the build is universal (`TARGETED_DEVICE_FAMILY = "1,2"`, iOS 15 or later), so it reaches iPhone and iPad. App Store Connect also offers iPhone and iPad apps on Apple silicon Macs and on Apple Vision Pro by default. Until Datebook has been tried there, untick both under **Pricing and Availability**, and keep the website saying "iPhone and iPad".

**Review notes**:

> Datebook opens to an empty welcome card. To see it with dates, tap "Start with an empty card", type a name, pick a date and tap Save; repeat for two or three people. Contacts and Calendar are only asked for when you tap Import and pick them. Nothing is sent anywhere: the app makes no network calls.

Sign-in required: No.

### App Privacy

**Privacy policy URL**: https://yogigoodman.github.io/datebook/privacy.html

**Do you or your third-party partners collect data from this app?** No. The label then reads "Data Not Collected".

Datebook reads Contacts, Calendar and photos only on the device and never sends them anywhere, so none counts as collected (Apple: data is collected when it is "transmitted off the device"). The privacy manifest (`ios/Runner/PrivacyInfo.xcprivacy`) declares no tracking and no collected data.

**Export compliance**: the app uses no encryption of its own (`ITSAppUsesNonExemptEncryption` is false in `Info.plist`), so no documents are needed.

**Pricing**: Free, all countries.

## Google Play

**App name** (30): Datebook

**Short description** (80): Birthdays and anniversaries as a deck of cards. Nothing leaves your phone.

**Full description**: the App Store description above.

**Category**: Lifestyle (Play allows only one).

**Privacy policy URL**: https://yogigoodman.github.io/datebook/privacy.html

**Content rating**: answer the questionnaire with no to every content question; expect "Everyone".

**Data safety**:

- Does your app collect or share any of the required user data types? **No.**
- Explain on-device use if asked: "Datebook reads birthdays and anniversaries from Contacts and Calendar, and photos you pick, only on the device to make cards. Nothing is sent off the device."
- Is all user data encrypted in transit? Not applicable: no data leaves the device.
- Can users request deletion? Deleting a card, or the app, deletes the data. There's no account.

**Permissions to explain**: Contacts and Calendar (read only, when the person imports), notifications (the monthly note and day-before nudges). Datebook declares no exact-alarm permission.

## Privacy policy and support pages

Both stores need a privacy policy URL and a support URL. They're the pages in `site/`, beside the home page used as the App Store marketing URL, published to GitHub Pages by `.github/workflows/pages.yml` whenever `site/` changes on `main`. To turn it on once: in the repository's **Settings › Pages**, set **Source** to **GitHub Actions**, then run the Pages workflow. Keep the privacy page in step with the app: if Datebook ever sends anything off the device, the page and both privacy forms change first.

## Still to make

- **App Store link on the home page.** When the listing is live, replace the "Coming soon to the App Store" badge in `site/index.html` with a link to it.

- **Play screenshots** from an Android phone. The iPhone captures are taller than Play's 2:1 limit, so they can't be reused.
