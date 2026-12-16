# 007. Card editor: plan

**Spec:** [spec.md](spec.md)

## Approach

The editor is a sheet route at `/card/new` and `/card/:occasionId/edit` (FR-001), pushed over whatever opened it with a `CustomTransitionPage` that rises from the bottom (`AppMotion.enter`, or a 150ms fade with Reduce Motion). Its top is the live card, kept the hero of the screen (D84): in the card's colour, the card's header row (the countdown top left once there is a date, the circle mark top right), then the photo centred above the name and what the date means ("Turns 61", then "Birthday · Tuesday · 15 December"), at least 3:4 of its width tall, changing as each field changes (journey 4). The photo is also the photo button. Under it sit the fields: name, occasion, a second person for anniversaries, a label for "other" dates, date, the year switch, colour, circle (new cards only) and the day-before nudge. Cancel, the title and Save share the top bar, as an iOS sheet's toolbar does; the title drops under the buttons only when the three can't share a line. Save stays at 40% opacity and is announced as dimmed until there is a name and a date, and a label for an "other" date (story 1.2).

The keyboard never resizes the sheet (D31): `resizeToAvoidBottomInset: false`, and the sheet's content moves up by `MediaQuery.viewInsetsOf(context).bottom` only as far as the focused field needs, with `AppMotion.enter`.

A `CardEditorViewModel` (a Riverpod `AsyncNotifier` family keyed by an `EditorTarget`: the route's occasion id, or null and an optional circle for new) holds an immutable `CardDraft`: people (one, or two for an anniversary, each an existing `Person` or a new one), kind, month, day, optional year, label, colour, circle and the nudge. A new draft takes its defaults from D52: Birthday, no year, No circle, the nudge off, and the colour from `leastUsedColor`, the palette colour least used so far (FR-003). Today and the cards are read once when the editor opens, so a draft never resets underneath the person. `save()` validates with `validateYearlyDate` and calls `CardRepository.saveCard` once (FR-002); reminders follow on their own, because `RebookReminders` watches the cards. After a save the sheet closes, Coming up brings the saved card to the front and `AppHaptics.saved` plays.

The date is picked, never typed (D30). The year is a separate, optional part of the date: "Include the year" turns it on and opens the picker with a year. On iOS, `CupertinoDatePicker` has no month-and-day mode, so the picker is two `CupertinoPicker` wheels (month, then the days of that month in a leap year), or a `CupertinoDatePicker` in `date` mode once a year is on. On Android it is Material's `showDatePicker`; without a year it shows the next leap year, so 29 February can be picked, and only the month and day are kept.

The first card ever saved is followed by one explanation sheet (story 4, D32, D35): "Get one quiet note a week before each month starts", Turn on and Not now. Turn on calls `NotificationService.requestPermission()` and, if allowed, rebooks at once (iOS drops bookings made before permission). Either way `notifications.explained` is written, so it never shows again. It is due after any new card while that flag is unwritten and notifications aren't allowed, which in practice is the first card; editing never shows it.

## Packages

PR D adds the photo picker:

```sh
flutter pub add image_picker
```

`image_picker` is the Flutter team's plugin for the system photo picker (Photos on iOS, the Android photo picker). It returns a file and resizes with `maxWidth`/`maxHeight`, so no image package is needed. Recorded as A21 in [decisions](../../docs/architecture/decisions.md). A `PhotoPicker` service wraps it, and a `PhotoRepository` copies the picked file into the `photos` folder beside the database (Application Support) as `<uuid>.jpg`; `Person.photoPath` holds that file name only, as the data model says. A new file per pick means Cancel never loses the old photo: picks that aren't saved are removed when the editor is left, and a replaced photo is removed after Save.

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/domain/models/card_draft.dart` | domain | `CardDraft`, `DraftPerson`, `isComplete`, `toOccasion()` and `toPeople()` |
| `lib/domain/models/card_color.dart` | domain | `leastUsedColor(taken)`: least used, ties in palette order (FR-003) |
| `lib/routing/routes.dart`, `router.dart` | routing | `Routes.newCard({circleId})`, `Routes.editCard(id)` and the two sheet routes |
| `lib/ui/card_editor/view_models/card_editor_view_model.dart` | ui | `CardEditorViewModel`, `CardEditorState` (draft, original, people to choose from, circles) |
| `lib/ui/card_editor/widgets/card_editor_screen.dart` | ui | The sheet: top bar, header, name, date and year, Delete, keyboard movement, discard confirmation |
| `lib/ui/card_editor/widgets/editor_header.dart` | ui | `EditorHeader` (D84), laid out by `NameRoom` |
| `lib/ui/core/ui/fitted_name.dart`, `lib/ui/core/ui/name_room.dart` | ui | `FittedName`, a name that wraps between words and shrinks to 75% at most, and `NameRoom`, the card's column that gives a long name the sphere's room (D87) |
| `lib/ui/card_editor/widgets/date_field.dart` | ui | `pickDate(...)`: the platform picker, the optional year |
| `lib/ui/card_editor/widgets/editor_fields.dart` | ui | `KindField`, `SecondPersonField` (an `Autocomplete` over people on cards), `ColorSwatches`, `CircleField` |
| `lib/config/dependencies.dart` | config | `circlesProvider`, which the editor reads once for the circle field |
| `lib/ui/card_editor/widgets/notifications_explainer.dart` | ui | `explainNotificationsIfDue(...)`: the one-time explanation sheet (story 4), shown by Coming up after a new card is saved |
| `lib/domain/use_cases/explain_notifications.dart` | domain | `ExplainNotifications`: `isDue()` (not explained, not allowed) and `answer(turnOn:)` (write the flag, ask, rebook if allowed) |
| `lib/data/services/notifications/notification_service.dart` | data | `areAllowed()`, so the explanation never shows once notifications are on |
| `lib/ui/card_editor/widgets/sheet_transition.dart` | ui | `sheetPage(...)`: rise, or fade with Reduce Motion |
| `lib/ui/coming_up/...`, `lib/ui/card_detail/...` | ui | Add (+) and Edit enabled; Coming up shows the saved card |
| `lib/ui/core/ui/form_rows.dart` | ui | `ChoiceField`, `FieldGroup`, `SwitchRow` and `DestructiveRow`: the editor's rows, native on each platform (D89); `FormColors` and `formDecoration` for its surfaces and text levels (D92) |
| `lib/ui/core/ui/confirm.dart` | ui | `confirm(...)`: the platform confirmation shared by Delete and Discard, an action sheet on iOS (D90) |
| `lib/ui/core/ui/card_actions.dart` | ui | `CardAction.edit` joins `enabledCardActions` |
| `lib/data/services/photos/photo_picker.dart` (PR D) | data | `PhotoPicker`: the system picker, resized to 3x the sphere |
| `lib/data/repositories/photos/photo_repository.dart` (PR D) | data | `PhotoRepository`: the folder, choose (pick and copy in), delete |
| `lib/ui/core/ui/card_view.dart`, `face_sphere.dart` (PR D) | ui | `CardView.photo` for a one-person card; the sphere shows it, or the initials if it can't be read |
| `lib/l10n/app_en.arb` | ui | The messages below |

## Types and signatures

```dart
// lib/domain/models/card_draft.dart
@freezed
abstract class DraftPerson with _$DraftPerson {
  /// [id] is an existing person's, or a new one made when the draft starts.
  const factory DraftPerson({required String id, required String name, String? photoPath}) = _DraftPerson;
}

@freezed
abstract class CardDraft with _$CardDraft {
  const factory CardDraft({
    required String occasionId,
    required List<DraftPerson> people, // one, or two for an anniversary
    required OccasionKind kind,
    required CardColor color,
    int? month,
    int? day,
    int? year,
    String? label,
    String? circleId,
    @Default(false) bool remindDayBefore,
  }) = _CardDraft;

  const CardDraft._();

  /// A name for everyone and a month and day (story 1.2).
  bool get isComplete;
  Occasion toOccasion();
  /// Keeps an existing person's notes; a new second person gets [newColor].
  List<Person> toPeople(Map<String, Person> existing, {required CardColor newColor});
}

// lib/domain/models/card_color.dart
CardColor leastUsedColor(Iterable<CardColor> taken);

// lib/ui/card_editor/view_models/card_editor_view_model.dart
typedef EditorTarget = ({String? occasionId, String? circleId});

final cardEditorViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CardEditorViewModel, CardEditorState, EditorTarget>(CardEditorViewModel.new);

// CardEditorState: draft, original, today, people by id, isNew; hasChanges.
class CardEditorViewModel extends AsyncNotifier<CardEditorState> {
  // `update` is taken by AsyncNotifier.
  void edit(CardDraft Function(CardDraft draft) change);
  /// Ok, or the date's validation failure as an InvalidOccasion.
  Future<Result<void>> save();
  Future<bool> delete();
}
```

## Messages

| Key | English |
|---|---|
| `newCardTitle`, `editCardTitle` | New card, Edit card |
| `saveButton` | Save |
| `nameField` | Name |
| `addDate` | Add the date |
| `dateField`, `yearKnown`, `doneButton` | Date, Include the year, Done |
| `kindOther` | Other |
| `occasionField`, `kindOther` | Occasion, Other |
| `labelField`, `labelHint` | Name of the occasion, For example, Name day |
| `secondPerson`, `secondPersonHint` | With, Choose or type a name |
| `colorField`, `colorName` | Colour, the seven colour names (a select on the colour) |
| `circleField`, `noCircle` | Circle, No circle |
| `dayBeforeField` | Remind me the day before |
| `discardTitle`, `discardKeep`, `discardConfirm` | Discard your changes?, Keep editing, Discard |
| `notALeapYear`, `yearOutOfRange`, `saveFailed` | {year} had no 29 February, and the other save failures |
| `explainTitle`, `explainBody`, `explainTurnOn`, `explainNotNow` | Get one quiet note a week before each month starts, …, Turn on, Not now |
| `choosePhoto`, `changePhoto`, `photoFailed` | Choose a photo, Change photo, Couldn't add that photo |

## Decisions

- **The card stays the hero, in proportion.** The first build scaled the stack's side-by-side card (made for phones in landscape) into the editor, which left the name about 45pt of width, broke it letter by letter and pushed the first field 370pt down. A flat strip with a small photo beside the name fixed the breaking but made the card look secondary. The header now lays out as the card does in portrait: a 128pt photo centred above the name in the card's 40pt name style, then what the date means, at least 3:4 of its width tall but no more than 45% of the window, so the name field still shows on the first screen and the rest scrolls (HIG Layout: "place the most important items near the top"). Larger text takes room from the photo first, down to 72pt, as on the card. A word wider than its line shrinks rather than breaking, as `adjustsFontSizeToFitWidth` does on iOS, and the lines under the name shrink with it so they never outgrow it. Under 480pt tall the photo sits beside the text, as the card does. D84 records it.
- **The year is its own switch.** Neither platform picker can leave the year out on its own, so "Include the year" adds it. On Android the yearless date is picked on a Month and a Day wheel in a dialog, as Android's own Contacts does, in a leap year so 29 February exists (D99; first the Material calendar on the next leap year, which showed a year that couldn't be changed); only the month and day are kept. A year that makes 29 February impossible is refused with a message (spec 002).
- **Saving brings the card to the front.** Coming up jumps to the saved card, so the person sees it land; the sheet's own close carries the motion.
- **The photo is the photo button.** Tapping it opens the picker, as in Contacts; a camera badge shows that it can be tapped, and screen readers hear "Choose a photo" or "Change photo". It applies to the first person and isn't a button on an anniversary, whose sphere shows both people's initials.
- **Editing a person edits them on every card.** Name, colour, photo and the nudge belong to the person (data model), so changing Mum's colour on her birthday changes her name-day card too. The editor says nothing about it; it's what people expect of a contact.
- **Delete in the editor** reuses spec 006's confirmation and leaves the editor and the detail behind it.
- **Circles can only be picked, not made,** until spec 010; with no circles the field shows No circle and nothing else. The field is for new cards only: a person can be in several circles, and moving or removing them belongs to Circles (spec 010), so editing a card leaves circles alone.
- **The second person.** Suggestions come from people on cards, matched by name, never the first person. Choosing one puts that person on the card. Typing renames a second person who is new or was already on this card; typing over someone just chosen starts a new person, so nobody else is renamed by accident.
- **In memory** turns the day-before nudge off when chosen; the person can turn it back on.
- **The explanation follows the first saved card, not app launch** (D32), and only when notifications aren't already allowed.

## Test plan

| Requirement or scenario | Test file |
|---|---|
| FR-003, `CardDraft` | `test/domain/models/card_draft_test.dart`: least used colour, complete, to occasion, keeps notes and photos |
| View model | `test/ui/card_editor/view_models/card_editor_view_model_test.dart`: defaults, editing, one `saveCard`, 29 February refused, delete, no reset |
| FR-001 | `test/routing/routes_test.dart` and the screen test: both routes, `circleId` pre-fills |
| FR-002, story 1 | `test/ui/card_editor/widgets/card_editor_screen_test.dart`: + to saved card in four taps; one `saveCard`; Save dimmed and announced; defaults; platform pickers |
| Story 2 | screen test: second person chosen or typed; one "Sam & Leah" card; In memory words |
| Story 3 | screen test: edit moves the card; Delete from the editor; discard confirmation |
| Story 4 | `test/domain/use_cases/explain_notifications_test.dart` and the screen test: after a new card only, Turn on asks and rebooks, a decline books nothing, Not now, never again, 200% text |
| Story 5 | screen test: colour live, the nudge saved, a photo chosen, saved and discarded; view model test: 3x size, replaced and unsaved photos removed; `test/data/repositories/photos/photo_repository_test.dart` with a fake picker; `card_view_test.dart` (PR D) |
| Edge cases | screen test: 29 February in a non-leap year refused; the keyboard moves the card, not the layout |
| FR-004 | screen test: labels, tap targets, contrast, 200% text on 320 × 568; names never break mid-word at 390 and 320 wide and at 200%; `test/goldens/editor_golden_test.dart` for the header |

## Risks

- **The keyboard and the sheet.** Moving the card by the keyboard height without resizing is easy to get wrong on small phones; the screen test pumps a 300pt inset at 320 × 568, and the device check covers both platforms.
- **The leap-year picker on Android** shows a year that isn't the person's. If it confuses on device, the fallback is a two-wheel month and day picker.
- **Photos.** `image_picker` behaves differently on each platform; the service is behind an interface and tested with a fake, and the device check picks a real photo.
