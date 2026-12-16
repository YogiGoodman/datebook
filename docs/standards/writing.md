# Writing

How Datebook words everything a person reads: cards, buttons, messages, notifications and screen-reader labels. Every string lives in `lib/l10n/app_en.arb`, with a description that says where it shows.

The rules follow [Apple's HIG on writing](https://developer.apple.com/design/human-interface-guidelines/writing), [Material's content design](https://m3.material.io/foundations/content-design/overview) and the [Google developer documentation style guide](https://developers.google.com/style). Where those differ, the choice made here is noted.

## Voice

- **Warm and respectful.** Datebook is about the people someone cares about, including people who have died. "In memory" and "Remembering Nana" are the words for those days; never "death", "anniversary of death" or a countdown that sounds like a celebration.
- **Plain and calm.** No exclamation marks, no jokes, no urgency ("Don't miss…"). Datebook sends one quiet note a month and talks the same way.
- **Polite without padding.** Say what happened and what to do next. Apple and Google both advise against "please" and "sorry" in routine messages, because they add length without adding meaning; politeness comes from being clear and never blaming the person.

## Sentences

- **Complete and accurate.** A line must say what it means on its own. "Mum's birthday is in 11 days", not "Next: Mum, in 11 days". Name the occasion, the person and when.
- **Name the thing.** "Couldn't delete the card", not "Couldn't delete". "Back to the first circle", not "Back to the first".
- **Errors say what failed, then what to do:** "Couldn't save the card. Try again." A file Datebook can't read says which files it can.
- **Buttons are verbs** that say what will happen: Add a card, Turn on, Delete circle. A confirmation's buttons repeat its action (Delete, Discard), never Yes or OK.
- **Numbers are digits** (3 people, 11 days), with plurals handled in the ARB's plural rules, never by adding "(s)".
- **Today and tomorrow** replace "in 0 days" and "in 1 day" everywhere.

## Style

- **Sentence case** for everything: titles, buttons, rows and menus ("New circle", "No results for "Zoe""). This follows Material and keeps both platforms the same; Apple's own apps use title case for some buttons in English, but sentence case is allowed and reads more calmly.
- **British spelling** in the English strings (colour, licences), as the rest of the app uses.
- **Curly quotes and apostrophes** in shown text: “Zoe”, Mum's.
- **Dates in the person's own format** from `CardWords`, never written into a string by hand ([date and time guide](../guides/date-and-time.md)).
- **No Oxford comma** in lists: "Family, School and Work".
- **People's names come first** and possessives follow them: "Sam & Leah's anniversary".
- **Inclusive words.** An anniversary's other person is "With", never "husband", "wife" or "partner", because anniversaries are for any two people (the owner chose "With" on 16 December 2026).

## Screen readers

- A card is read as one sentence: names, what the day means, the date and how far away it is.
- Icon-only buttons have a spoken name that says the action (Close, Search, Back).
- Decorative images, such as the faces in a circle's folder, are hidden from screen readers when the sentence already says it.

## Before adding a string

1. Write it as a sentence a person would say out loud.
2. Check it against the rules above and against similar strings already in `app_en.arb`.
3. Give it a description that says where it shows and what its placeholders hold.
