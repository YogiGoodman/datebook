# 019. Link a contact: plan

**Spec:** [spec.md](spec.md)

## Approach

The link already exists in the data: `Person.contactId`, the `people.contact_id` column (schema version 2) and the lookup Coming up makes on the day (`ComingUpViewModel._phones`). This spec only gives the editor a way to set it. `DraftPerson` gains `contactId`, `CardDraft.toPeople` writes it, and the editor shows a contact row that opens the system picker through `ContactsService`.

`flutter_contacts` already offers `FlutterContacts.native.showPicker()`, which needs no permission on either platform and returns the contact's id and display name, so no package is added (A31). Reading the number on the day still needs read access, so the editor asks for it right after the first pick when it hasn't been answered (D32), and says so under the row when it's off.

The row's name is read from Contacts when the editor opens (`nameOf`), never stored, so a renamed contact shows its new name and nothing new reaches the database or the exports.

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/data/services/contacts/contacts_service.dart` | data | `pick()` and `nameOf(id)` on the interface and the local service |
| `lib/domain/models/card_draft.dart` | domain | `DraftPerson.contactId`; `toPeople` writes it |
| `lib/ui/card_editor/view_models/card_editor_view_model.dart` | ui | loads links and names, `pickContact(index)`, `unlinkContact(index)`, the access state |
| `lib/ui/card_editor/widgets/contact_field.dart` | ui | the row, its action sheet and the Contacts-off line |
| `lib/ui/card_editor/widgets/card_editor_screen.dart` | ui | places a row under each name, none on "In memory" |
| `lib/l10n/app_en.arb` | ui | the row's strings |
| `testing/fakes/...` | test | the fake `ContactsService` gains `pick` and `nameOf` |

## Types and signatures

```dart
typedef PickedContact = ({String id, String name});

abstract interface class ContactsService {
  // ...existing members
  /// The system picker; null when cancelled. Needs no permission.
  Future<PickedContact?> pick();

  /// The contact's display name; null without access or a match.
  Future<String?> nameOf(String contactId);
}

// CardEditorState gains:
//   Map<String, String> contactNames;   // by contactId, read at open
//   DeviceAccess contactsAccess;
// CardEditorViewModel gains:
//   Future<void> pickContact(int person);
//   void unlinkContact(int person);
```

## Decisions

- **Placement.** The row sits in the first group, under its person's name, because it describes that person; an anniversary gets two, under each name.
- **Wording.** "Contact" with the contact's name or "None"; on an anniversary "Sam's contact". The action sheet reuses D86's shape: Choose another contact, Unlink contact, Cancel. The Contacts-off line: "Call and Message on the day need Contacts." with Open Settings.
- **Decision log.** A new D-entry for the row, citing HIG Action sheets and the Contacts app's linked-contact rows, lands with the code.

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| FR-003 | `test/domain/models/card_draft_test.dart` | `'toPeople keeps and changes the contact link'` |
| Story 1.1, FR-001 | `test/ui/card_editor/card_editor_screen_test.dart` | `'shows a Contact row, none on In memory'` |
| Story 1.2 to 1.4 | `test/ui/card_editor/card_editor_view_model_test.dart` | `'picks, changes and unlinks a contact; cancel keeps the original'` |
| Story 1.5 | `test/ui/coming_up/coming_up_view_model_test.dart` | `'a linked hand-made person gets Call and Message on the day'` |
| Story 2, FR-005 | `test/ui/card_editor/card_editor_view_model_test.dart` | `'asks for Contacts after the first pick only'` |
| Story 3 | `test/ui/card_editor/card_editor_screen_test.dart` | `'an anniversary has a contact row per person'` |
| Story 4 | `test/ui/card_editor/card_editor_view_model_test.dart` | `'an empty name takes the picked contact's name'` |
| FR-006 | `test/data/export/...` | existing export tests, unchanged |

## Risks

- `showPicker` throws on a platform without it (tests, desktop): the service catches it and returns null, and the fake stands in for tests.
- iOS limited access hides some contacts' numbers: Story 2.3 shows the line, and the device check covers it.
