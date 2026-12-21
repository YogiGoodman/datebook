# Device checks

The checks a person runs on an iPhone and an Android phone before a spec is marked done. Tests cover behaviour; these cover what only a real screen, a real keyboard and the real system dialogs can show. Each step says what to do and what you should see. Note anything that differs, with a screenshot.

Commands run from the repository root on your Mac. `<ios>` is your simulator or phone name and `<android>` your emulator or phone id, both from `flutter devices` (for example `iPhone` and `emulator-5554`).

## 0. Get ready

```sh
git checkout main && git pull
flutter pub get                       # packages and the generated strings
dart run build_runner build           # generated models
(cd ios && pod install)               # after any new plugin, such as image_picker
flutter devices                       # find <ios> and <android>
```

Start from a fresh install, so first-run behaviour shows:

```sh
xcrun simctl uninstall booted com.smallhourscraft.datebook    # iOS simulator
adb -s <android> uninstall com.smallhourscraft.datebook       # Android
```

On a physical iPhone, delete the app from the Home Screen instead. A phone used for the first time needs the steps in [running on your own devices](../setup.md#running-on-your-own-devices).

Run the app, one platform at a time:

```sh
flutter run -d <ios>
flutter run -d <android>
```

In the terminal, `r` reloads after a code change and `q` quits. On a physical phone, add `--release` (`flutter run --release -d <ios>`): the app then keeps working with the cable out, and motion looks as it will for people.

## 1. Welcome, first card and the notifications sheet (specs 008, 007 and 004)

1. Launch the app in light and then dark appearance. The launch screen is a plain background in the page colour, with no icon or logo (Android 12 and later too), and the welcome appears with no white or black flash. Nothing asks for a permission. iOS keeps the old launch screen until the app is deleted.
2. The empty stack shows the welcome card "Keep the dates that matter" with Start with an empty card and Import, which opens a file, Calendar and Contacts. Tap **Start with an empty card**.
3. The editor rises from the bottom: Cancel on the left, "New card" in the middle, Save on the right and dimmed. On iOS Cancel is a ✕ on a grey circle and Save a ✓ in a filled circle; on Android Cancel is a close icon on a grey circle and Save a filled button with the word (D96, D97). With VoiceOver or TalkBack they read "Cancel" and "Save".
4. Type a name. The field stops at 100 characters and shows a counter such as "90/100" only in the last 10 (D85). Paste a 100-character name: the card's photo shrinks to make room, the name wraps only between words, and if it still doesn't fit its last line ends in "…" (D87). Save it: on Coming up the date row stays on the card, and the detail shows the whole name, scrolling with the dates. The card at the top, in its own colour, shows it under a large photo circle, as on the card itself. The card takes about a third of the screen and the **Name** field is still visible below it; the rest of the fields scroll. Save is still dimmed.
5. Tap **Add the date**. iOS shows two wheels (month and day) with Done; Android shows a Month and a Day wheel with no year, which keep their width as the month changes (D99). Pick a date and confirm. The card now reads "Birthday" and "Weekday · date", and the countdown ("In N days", "Today" or "Tomorrow") appears in its top left corner, as on Coming up. Add a card from inside a circle and the circle's name shows in the top right corner. Save is no longer dimmed.
6. Tap **Save**. You feel the success haptic (phone only), the editor closes and the new card is in front.
7. The sheet "Get one quiet note a week before each month starts" appears, with the switch "Also remind me the day before each date" on. Tap **Turn on**, then **Allow** in the system prompt. Edit the card: Remind me the day before is on. Start a new card: it's on there too (A34).
8. Add a second card. The sheet doesn't appear again. On a phone that answered the sheet before 18 December 2026, a new card also starts with Remind me the day before on (D126).
9. Add a birthday dated today and reopen the app. It is in front and reads "Today"; its date tile is dark (light in dark mode), and it has a thin border in a stronger shade of its own colour that stays all day and doesn't move. Switch to dark mode: the border is a lighter shade and still clear. "Today" is a dark pill with a small balloon (D133), the date tile has no candle, and three small balloons float up from the bottom of the card once, slowing as they arrive and swaying gently until they settle in the top corner. The rise starts once the editor and the notifications sheet have closed, not behind them. Close and reopen the app: the balloons are already resting. Tap them, or tap Today: they rise again, and the card doesn't open. With Reduce Motion (Remove animations on Android) on, on another birthday the balloons are simply there. Make it an anniversary: the pill and balloons are hearts. Make it "In memory": only the tile changes (D127, D131).

Check that reminders were booked:

```sh
flutter test integration_test/reminders_test.dart -d <ios>
flutter test integration_test/reminders_test.dart -d <android>
```

Both end with "All tests passed!". On iOS, if you tapped Don't Allow earlier, delete the app and start again.

## 2. Anniversary, In memory and Other (spec 007)

1. Tap **+**. Type "Sam". Under Occasion, choose **Anniversary**. A "With" field appears.
2. Type "Le" in With: no names are suggested, even if someone on a card starts with those letters. Finish typing "Leah", add a date and Save. One card names both people, such as "Sam & Leah".
3. Tap **+** again. Type a name, choose **In memory**, add a date with **Include the year** on, and Save. The card shows no age and no celebratory words.
4. Tap **+**. Type a name and choose **Other**. Save stays dimmed until "Name of the occasion" has a label such as "Name day". Save, and the card shows the label.

## 3. Photos (spec 007)

Put a photo on the simulator or emulator first:

```sh
xcrun simctl addmedia booted ~/Pictures/any-photo.jpg     # iOS simulator
```

On the Android emulator, drag a JPEG from Finder onto its window; it lands in Downloads, which the photo picker shows. On a phone, use any photo you have.

1. Edit a birthday for one person. Tap the photo circle (it has a small camera badge). A sheet offers **Choose a photo**, **Choose an avatar** and **Cancel** (section 3b). Tap **Choose a photo**: the system photo picker opens. iOS doesn't ask for permission to your library, which is expected.
2. Pick a photo. It shows in the circle at once. Tap **Save**.
3. The photo shows on the card in Coming up, and in the detail when you tap the card.
4. Edit again, pick a different photo, then **Cancel** and **Discard**. The card still shows the first photo.
5. Edit again and tap the photo. iOS shows an action sheet with **Remove photo** (red, at the top), **Choose another photo**, **Choose an avatar** and **Cancel**; Android shows the same choices in a sheet from the bottom. Tap **Remove photo**: the initials come back. Tap **Save**: the card shows the initials everywhere (D86).
6. On an anniversary, the circle shows both initials and is a button for the couple's own photo (section 3a).

## 3a. An anniversary's photo (spec 018)

1. Edit an anniversary for two people who each have their own photo. The sphere shows the initials. Tap it, then **Choose a photo**: the photo picker opens. Pick a photo of them together and Save.
2. The anniversary shows the new photo on Coming up, in the opened card and in search. Each partner's own birthday card still shows their own photo, and a circle's faces show the people, not the couple (D130).
3. Edit it, tap the photo, **Remove photo** and Save: the initials come back.
4. Choose a photo again, then change the occasion to **Birthday** and Save: the card shows the first person's own photo.
5. Export as Datebook, delete the anniversary, and import the file: the anniversary comes back with its photo.

## 3b. Animal faces (spec 020)

1. Add a birthday and tap the photo circle, then **Choose an avatar**. A sheet titled "Choose an avatar" shows 20 round animal faces: bear first, octopus last, no bear-and-cat pair. Each face is crisp, with its own pastel background, and none looks cross.
2. Tap the panda: you feel the selection tick, the sheet closes and the card shows the panda. Save: the panda shows on Coming up, in the opened card and in search, and is still clear at search's small size.
3. Edit again, tap the panda: the sheet offers **Choose another photo**, **Choose an avatar**, **Remove photo** and **Cancel**. Choose the koala, then **Cancel** and **Discard**: the card still shows the panda.
4. On an anniversary, **Choose an avatar** shows the bear and cat with a heart first. Choose it and Save; each partner's own card keeps their own picture.
5. On an "In memory" or Other card, tapping the circle opens the photo picker straight away, with no animals.
6. Open **Choose an avatar** and close it with ✕, then again with a swipe down (and the back gesture on Android): nothing changes.
7. With VoiceOver or TalkBack, the circle reads "Choose a photo or avatar", the sheet's title is read first, and each face reads its animal's name ("Panda", "Bear and cat"). At the largest text size the faces keep their size and the sheet scrolls.
8. In dark mode, the faces keep their light backgrounds and read as pictures on the card.
9. **Settings › Open-source licences** lists **Fluent Emoji**; open it: Microsoft's MIT notice, "Copyright (c) Microsoft Corporation.", in full.

## 4. Edit, move and delete (specs 006 and 007)

1. Touch and hold a card for about a second. iOS shows the system menu with a preview of the card; Android shows a menu at your finger. Delete is last and red.
2. Choose **Edit**. Change the date to one further away and Save. The card moves to its new place and stays in front.
3. Tap the card to open its detail. Drag it down past about a quarter of the screen: it closes. Drag a little and let go: it springs back.
4. Open the detail again: Close is at the top left (a ✕ on iOS) and **Edit** at the top right, both on a soft circle or capsule in the card's colour, with Add to circle, Share and Delete at the bottom. Tap **Edit**. The editor is a grey sheet (dark grey in dark mode) with lighter grouped rows, on both phones. On iOS the Name field shows "Name" as a placeholder inside it; on Android "Name" is a label that floats above the typed name. The Colour label, labels above a value and the values in rows are dimmer than the typed name and the row titles, and no field has a white or black outline. Every row starts with a small icon, Name and an Other date's label included, and the typed text lines up with the row titles. Rows feel roomy, not squeezed (at least 52pt on iOS), with a clear gap between groups. Remind me the day before sits in the date group. Occasion and Circle are rows showing their value, with ⌃⌄ on iOS and ▾ on Android, that open a menu with a check on the current one; Date is a row too. The Circle row shows only on a new card once a circle exists. Delete is a centred red row with no icon. Tap **Delete**: iOS shows an action sheet from the bottom with a red Delete and Cancel; Android shows a dialog. Confirm. The editor closes and the card is gone from Coming up.
5. Edit any card, change the name, tap **Cancel** (the ✕). "Discard your changes?" appears (an action sheet on iOS, a dialog on Android); **Keep editing** stays, **Discard** leaves without saving.
6. Edit a card and look at Colour: twelve swatches in two rows, in rainbow order (Peach, Coral, Butter, Sand, Sage, Mint, Lagoon, Sky, Periwinkle, Lilac, Orchid, Rose). Pick each of the five new ones (Coral, Sand, Lagoon, Periwinkle, Orchid) and Save: the card's text stays easy to read, in light and dark mode. VoiceOver or TalkBack reads each swatch's name (D125).

## 5. Settings (spec 009)

1. On Coming up, tap the gear at the bottom left. Settings rises from the bottom with ✕ at the top left and "Settings" in the middle.
2. With notifications allowed, the first group reads **Monthly digest**, "A week before each month with dates", with the switch on, and **Time** at 9:00 AM (or 09:00 if the phone uses 24-hour time).
3. Tap **Time**. iOS shows the time wheels with Done; Android shows the Material clock. Pick another time and confirm: the row shows it. Run the reminders check from section 1: every reminder is now at that time.
4. Turn **Monthly digest** off. The Time row goes. The reminders check shows no digests; day-before nudges stay. Turn it back on: Time returns with the time you chose.
5. **Export** has a chevron and opens the export formats (section 8a), with the line about the phone's own backup under it. **Version** shows the app's version, and **Open-source licences** opens the licence list. "Nothing leaves your phone." sits under About.
6. Turn notifications off for Datebook in the system settings and come back. Settings now reads "Monthly digest is off" and "Notifications are off for Datebook." with **Turn on notifications**. Coming up says nothing about it. Tap **Turn on notifications**: Datebook's notification page in the system settings opens (on a fresh install where you chose Not now on the first card, the system prompt shows instead). Allow notifications there and come back: the switch is back.
7. Tap ✕: Settings slides away to Coming up.

## 6. Circles (spec 010)

1. On Coming up, tap **Circles**. The screen cross-fades to one card, "Group the people you think of together", with **New circle**. Nothing else in the app mentions circles yet, but a card's hold menu still lists **Add to circle**.
2. Tap **New circle**. The sheet rises with ✕, "New circle" and Create dimmed. Tap **Family**: the name fills and Create lights. Pick a colour, tick three people and tap Create. The Family card is in that colour and shows the group icon, "Circle · 3 people", their three faces in a triangle, "Family" and "…'s birthday is in N days". Edit a circle down to one person and to two: one large face, then two overlapping. Untick everyone: a dashed folder, "No one in this circle yet" and **Add people**, which opens Edit circle.
3. Tap + at the bottom right: a menu offers **New card** and **New circle**. Make a second circle; it comes to the front. Swipe between the two circles as on Coming up, and tap the left edge to go back.
4. Tap **Coming up** and back to **Circles**: each side is where you left it.
5. On Coming up, hold a card, choose **Add to circle** and pick a circle: the card shows the circle's dot and name at the top right. Open the menu again: that circle is ticked. Do the same from an opened card's actions row.
6. Hold a circle card: **Edit circle** opens the sheet with its members ticked; rename it, untick someone, tap Done. **New card** first in its grid opens the editor with the circle filled in. **Delete circle**, confirmed, removes the circle and keeps its people and their cards.
7. With VoiceOver or TalkBack, a circle card reads as "Family, circle of 3 people" with Next card and Previous card; the last circle has no Next card.
8. Tap the Family card. It flies up into a short lid with Back, "Family", "Circle · 3 people" and **Edit**, no faces and no +, and the people's cards rise from under it one after another as a stack like All dates, the soonest first, the last open with its date tile; each other card shows its face, name, "Birthday · 9 Jun" and countdown, readable, with no gap. The lid is no taller than its contents.
9. Tap a folded card in the pile: it opens in place and the open one folds. Tap the open card: it opens as the opened card with Edit and its actions. Close it, or swipe it down: it goes back into the pile. Hold a card: its menu shows Edit, Add to circle, Share and Delete.
10. Tap Back, then open Family again and tap the lid itself: both gather the cards and the lid flies back into the circle card. On iPhone, swipe from the left edge slowly: the screen follows your finger; let go halfway and it settles back; swipe on and it closes. On Android, start the back gesture: the screen follows it, and cancelling leaves it open.
11. Inside Family, tap **Edit**: Edit circle opens with the members ticked and New card first. Tap New card: the editor opens with Family filled in; save, and the new person joins the pile.
12. Turn on Reduce Motion (iOS) or Remove animations (Android) and open a circle: the screen cross-fades in under a fifth of a second with no flight.
13. On Coming up, the selected half of Coming up | Circles is clearly lighter (white with a shadow on iPhone in light mode, grey in dark).
14. Swipe past the last circle: "That's all your circles" with **Back to the first circle** only.
15. On Coming up, tap the circle capsule at the top of a card in Family: Family opens. For a card in two circles, the capsule says "Family +1" and a tap asks which.
16. Inside Family, hold a card: the same menu as on Coming up. Tap Edit, change something and save: you're back on the pile, and Back goes home.
17. Edit any card: the **Circles** row shows "Family" or "None"; tick and untick circles in its menu, save, and the card's capsule follows.
18. Hold a card in Family and tap Add to circle: Family is ticked. Tap it: it unticks and the list stays open; tick Work too, then tap **Done**. The card leaves Family and joins Work, and its capsule follows; the card stays on Coming up.
19. In Add to circle tap New circle: only a name prompt appears, with Create dimmed until you type. Type "Book club" and tap Create: you're still on the same card, now with a Book club capsule.
20. Make a circle with no one in it and tap its dashed folder: Edit circle opens to add people.

## 7. Search and jump (spec 011)

Have more than seven cards, including one whose name has an accent (Zoë).

1. On Coming up, pull the front card down slowly: a magnifying glass fades in at the top, and past about a finger's width you feel one light tap. Let go: the search field rises above the keyboard, the stack dimmed behind. A short pull springs back and does nothing.
2. Type "zoe": Zoë's card is listed with its face, what it is, and "In N days · date". Type a few letters of a family name: everyone who has it is listed, soonest first. Tap one: search closes and that card is in front.
3. Type a name no one has: "No results for “…”", "Check the spelling or try a new search." and **Add a card for “…”** as a tinted button (a tonal one on Android). Tap it: the editor opens with that name filled in.
4. Open search with the magnifying glass in the bottom bar: the keyboard rises at once, the first time too. Close it with ✕ on iPhone, and with the arrow or the back gesture on Android: the stack is where it was. On Circles there is no magnifying glass.
5. Tap the "1 of N" counter: left of its middle goes back a card, right goes forward; it no longer opens a month list (spec 016).
6. With VoiceOver or TalkBack, the magnifying glass reads "Search", the counter reads "Card 1 of N", and a result reads its card.
7. With Reduce Motion on, a pick from search lands at once.

## 7a. All dates (spec 016)

Have cards in at least three months, a couple's anniversary, and one date today or tomorrow.

1. On Coming up, the All dates toggle (a calendar month grid) sits between the counter and the magnifying glass. With no cards it isn't there. On Circles it isn't there.
2. Tap it: Coming up changes in place, with no sheet and no ✕; the switch and the bar stay, the toggle becomes a stack of cards, with no highlight, and the counter says "N dates". The months run from this one, each under its name in large type ("January"; with the year once it turns) and "N dates" on the right; months with no dates are left out.
3. Each month's cards lie in a stack in their own colours, each overlapping the one before. Every card shows its face, the names, "Turns 61 · 12 Jan" (or "Birthday", "Anniversary", "In memory" or the label) and "In 8 days", "Tomorrow" or "Today". Each month's last card shows whole with its date tile, what it means and the weekday. A couple shows one face with both initials. Two cards of the same colour next to each other stay apart: the lower one casts a soft shadow on the one above. Check this in a circle too. Check the colours in light and dark.
4. In a month of three, tap the first card: it opens in place and the last card folds, in one smooth move, with nothing over the list and no gap between the open card and the next. The open card's date tile shows whole, and a folded last card is no taller than the others' peek. Tap the middle card: the first folds and the middle opens. Tap the open card: nothing happens. Other months keep their open card. With Reduce Motion on, the cards swap without the spring. Swipe Coming up to a later card first, then switch to All dates and tap the card-stack toggle: the stack fades in and slides down a peek into place, at that same card, in the same spring as All dates; no other card shows. Switching to All dates, the view fades in and each month's open card slides down into place, the top month first; nothing else moves. With Reduce Motion on, both ways only fade. Switch to All dates again, search for someone and pick them: the cards come back at that person.
5. With VoiceOver or TalkBack, a card reads as one sentence, "Mum, Turns 61, Tuesday 12 January, In 8 days", as a button, and each month heading is a heading.
6. At the largest text size the countdown moves under the name; nothing is cut or hidden under the next card.
7. With 200 cards, All dates opens and scrolls without a stutter.

## 8. Import (spec 012)

Put a vCard from Contacts (share a contact as a card), a `.ics` export from Google Calendar and a CSV saved from Numbers or Excel where the phone can reach them (Files on iPhone, Downloads on Android). Have one person already in Datebook who is also in a file.

1. Open Settings: **Import** sits above Export. Tap it: an action sheet on iPhone, a bottom sheet on Android, with a line saying which files Datebook reads, **Import from Contacts**, **Import from Calendar**, **Import a file** and Cancel.
2. Tap **Import a file** and pick the vCard. The preview rises with ✕ and "From a file": the cards two to a row in their colours, each with a tick, and "N of N selected" with **Add N cards** at the bottom. Contacts saved without a year show no year.
3. Pick the CSV: the person already in Datebook is unticked with "Already in Datebook". Tap a card: its tick goes and comes back, with a light tap each time. **Select none** dims Add; **Select all** ticks every card.
4. Tap **Add**: you feel the save tap, the sheet closes and Coming up is on the soonest imported card. The first time, the notifications explanation follows.
5. Pick the `.ics`: its yearly all-day events are there, "Mum's birthday" as Mum's birthday, and the line under the cards counts the events that aren't yearly.
6. Pick a photo or a PDF: "Datebook couldn't read this file…" with Done. Cancel the picker: Settings stays as it was.
7. With VoiceOver or TalkBack, a preview card reads its names, what it is and the date, and whether it is ticked.
8. With Datebook closed, open the vCard from Files (iPhone) or Downloads (Android), choosing Datebook: Datebook opens on Coming up with the file's preview over it.
9. With Datebook open on Settings, share the `.ics` from Mail or Gmail to Datebook: its preview rises over Settings, and ✕ goes back to Settings. On iPhone, a `.datebook` file in Files shows "Datebook file" as its kind and opens in Datebook when tapped.
10. Open a zip or a PDF with Datebook from Android's Open with: "Datebook couldn't read this file…" with Done.

**Contacts.** On a fresh install with a few contacts that have birthdays and anniversaries, including a couple who name each other as spouse with the same anniversary, and one contact already in Datebook:

11. Nothing asks for Contacts at launch. On the welcome card tap **Import**, then **Import from Contacts**: the system prompt shows "Datebook reads birthdays and anniversaries to make cards. Nothing leaves your phone." Allow it (on iPhone, also try **Limit access** with two contacts chosen: only theirs appear).
12. The preview says "From Contacts": a card per birthday and anniversary, the couple's anniversary as one card with both names, birthdays saved without a year showing none, and the contact already in Datebook unticked with "Already in Datebook". **Add** saves them as in step 4.
13. Delete the app, install it again and tap **Don't Allow** at the prompt: nothing else shows, and the welcome card is unchanged, with **Import** still there. In Settings, **Import** → **Import from Contacts** shows "Contacts is off for Datebook" with **Open Settings**, which opens Datebook's page in the system Settings. Turn Contacts on there and come back: Import from Contacts works.

**Calendar.** With a calendar holding a yearly all-day "Mum's birthday", a yearly "Diwali party" and some meetings, and the phone's Birthdays calendar on:

14. Settings → **Import** → **Import from Calendar**: the system prompt shows "Datebook reads the yearly events in the calendars you choose to make cards. Nothing leaves your phone." Allow it.
15. "Choose calendars" lists the phone's calendars with switches, all off, without Birthdays; **Show dates** is dimmed. Turn one on: "1 calendar chosen", and Show dates works. Tap it: the preview "From Calendar" replaces the list, with Mum's birthday and a "Diwali party" day, no year on either, and no meetings.
16. Decline Calendar on a fresh install, then tap **Import from Calendar** again: "Calendar is off for Datebook" with **Open Settings**.
17. Add cards from any source: Coming up moves to the soonest one, and no message shows. Delete a card (from the detail, the hold menu and the editor) and a circle: no message shows; the card or circle just goes. A failure, such as a save that didn't work, shows a note that leaves after about 4 seconds: on iPhone a frosted capsule at the top with a warning symbol; on Android a dark snackbar at the bottom, above the bottom bar, with the text at the start. The bottom buttons stay usable while it shows (D123).

**Call and Message.** With a contact imported from Contacts whose birthday is today, and with a mobile number:

17. Coming up's card for them shows **Call** and **Message** under "Birthday", each a comfortable finger's height. Call opens Phone with their number; Message opens a new message to them.
18. A shared anniversary today where both people have numbers: Call asks "Call Sam" or "Call Leah" (an action sheet on iPhone, a dialog on Android).
19. An "In memory" card today, a person with no number, or Contacts turned off in Settings: no buttons, just the usual line.
20. With VoiceOver or TalkBack on that card, the actions list "Call …" and "Message …".

## 8a. Export (spec 013)

Have cards in a circle, one person with a photo, an "In memory" day, and Contacts, Calendar and Numbers or Sheets on the phone.

1. Open Settings and tap **Export**: an action sheet on iPhone, a bottom sheet on Android, with "Choose how to export your dates.", **Datebook backup**, **Contact cards (vCard)**, **Calendar file (.ics)** and **Spreadsheet (CSV)**, each with its line, and Cancel.
2. Tap **Datebook backup**: the sheet rises with ✕, every card ticked in two columns, "N of N selected" and **Export N cards**. **Include photos** is off with "Photos go wherever you send this file."
3. With circles, the chips **All** and each circle sit above the cards. Tap a circle: only its cards stay ticked. Tap a card: its tick goes and comes back with a light tap. **All** ticks every card again. **Select none** dims Export.
4. Tap **Export**: the share sheet opens with `datebook-YYYY-MM-DD.datebook`. On iPad it points at the Export button. Save it to Files, close the share sheet: the export sheet is still there. Close it with ✕.
5. Import that file on another phone or after deleting a card: everything comes back with no duplicates, and no photos. Export again with **Include photos** on and import it: the photo comes back. The switch is off again the next time.
6. Export **Contact cards (vCard)**: the line under the cards says how many In memory or other days aren't in vCard files. Open the file in Contacts: each person's birthday and anniversary are there, with no year where Datebook has none.
7. Export **Calendar file (.ics)** and add it to Calendar: each date repeats every year as an all-day event, named "Mum's birthday", and a 29 February date shows on 28 February in common years.
8. Export **Spreadsheet (CSV)** and open it in Numbers or Sheets: one row per date with name, kind, date, label and circles; accented names read correctly.
9. With VoiceOver or TalkBack, the formats, the chips, each card's tick and the switch read their names and states.
10. Hold a card and tap **Share**, then open a card and tap **Share** in its actions row: each time the share sheet offers a portrait picture named after the person (such as `Mum.png`): the card's colour edge to edge, the face or photo in faint rings, the name, a line such as "Turns 61 · 10 January" and a small "Datebook" at the foot, with no countdown. It is light even in dark mode. A remembrance day has one ring. Send it in Gmail, WhatsApp or Messages: it arrives as an image, uncropped. On iPad the sheet points at the screen and doesn't crash (D124).

## 9. Keyboard, large text and appearance (all screens)

Keyboard: edit a card and tap **Name**. The keyboard rises over the sheet without the layout jumping, and you can scroll to every field above it (D31).

Large text. On the simulator or emulator:

```sh
xcrun simctl ui booted content_size accessibility-extra-extra-extra-large   # iOS, largest
xcrun simctl ui booted content_size large                                   # iOS, back to default
adb -s <android> shell settings put system font_scale 2.0                   # Android, 200%
adb -s <android> shell settings put system font_scale 1.0                   # Android, back
```

On a phone: iOS Settings > Accessibility > Display & Text Size > Larger Text; Android Settings > Display > Font size.

At the largest size, check Coming up, the detail and the editor:

- No name or word is broken in the middle or cut off. In the editor, the photo gets smaller to make room, a single very long word shrinks to fit, and "Birthday" and the date are never larger than the name.
- In the editor, the title drops under Cancel and Save when they can't share a line.
- Turn the phone to landscape with the editor open: the photo moves beside the name.
- Nothing overflows (no yellow and black stripes in a debug build).

Dark mode and contrast:

```sh
xcrun simctl ui booted appearance dark       # iOS (light to undo)
adb -s <android> shell cmd uimode night yes  # Android (no to undo)
```

Also turn on Increase Contrast (iOS) and High contrast text (Android) once and look over each screen.

Reduce Motion: iOS Settings > Accessibility > Motion > Reduce Motion; Android Settings > Accessibility > Remove animations. Opening the editor and the detail fades instead of sliding or growing.

Screen reader: on a phone, turn on VoiceOver (iOS) or TalkBack (Android). Swipe through the editor: every field has a name; the photo reads "Choose a photo, button"; a dimmed Save reads as dimmed. On the simulator, Xcode > Open Developer Tool > Accessibility Inspector shows the same labels.

## 10. Smoothness (spec 005, SC-003)

Profile builds run only on a physical phone, not a simulator:

```sh
flutter run --profile -d <your-phone>
```

1. With a dozen or more cards, swipe through the stack quickly, then turn on Remove animations or Reduce Motion and swipe again.
2. In the terminal, press `P` to show the performance overlay. Both bars should stay under the green line while swiping; red spikes mean dropped frames.
3. On iPhone, with a card far down the stack in front, tap the status bar: the riffle runs back to today without stutter.

SC-003 asks for 48 cards. Until import (spec 012) exists, that means adding them by hand, so a dozen is enough for a first look.

## Recording the result

Tick the device check task in each spec's `tasks.md` (004 T015, 005 T020, 006 T010, 007 T012) in a pull request that says which phones and OS versions you used, and attach screenshots of anything that looked wrong.
