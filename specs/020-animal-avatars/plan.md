# 020. Animal faces for a card: plan

**Spec:** [spec.md](spec.md)

## Approach

An animal face is a bundled JPEG that becomes an ordinary photo the moment it is chosen (spec FR-003, the owner's choice of 19 December 2026). So nothing in the data, the `.datebook` file or the surfaces that show a card changes: they already show `photoPath`. The work is the editor's sheet in front of the picker, the grid of faces, one repository method that copies a face into the photos folder, the assets themselves and the licence notice.

`AnimalFace` is a pure Dart enum in the domain: each face's asset path, and which faces a kind of card offers (none for "In memory" and Other, the couple first on an anniversary). `PhotoRepository.storeFace` loads the asset through an injected `AssetBundle` and stores the bytes through the existing `store`, so a face gets a fresh `<id>.jpg` like an imported photo. The editor's view model gains `chooseAnimal`, which tracks the file with picked photos, so Cancel, replace and Save clean up exactly as they do for a photo (D86).

The assets are built by `tool/avatars/generate.sh` from the unmodified Fluent Emoji 3D PNGs, which are kept in `tool/avatars/fluent/` with the upstream licence, so a face can be rebuilt or added without going back to GitHub. Fluent's 3D PNGs are 256 px; each is drawn at 65% of a 1024 canvas on a pastel background, matching the faces in the store screenshots, then scaled to 588 px (the sphere at 3x) and saved as JPEG quality 85, the same quality as a picked photo.

## Files

| File | Layer | What it holds |
|---|---|---|
| `lib/domain/models/animal_face.dart` | domain | `AnimalFace` enum, `asset`, `offeredFor(kind)` |
| `lib/data/repositories/photos/photo_repository.dart` | data | `storeFace(face)`, an injectable `AssetBundle` |
| `lib/ui/card_editor/view_models/card_editor_view_model.dart` | ui | `chooseAnimal(face)` |
| `lib/ui/card_editor/widgets/photo_actions.dart` | ui | the sheet: photo, animal, remove, cancel (D132) |
| `lib/ui/card_editor/widgets/animal_sheet.dart` | ui | `chooseAnimalFace`, the grid |
| `lib/ui/card_editor/widgets/card_editor_screen.dart` | ui | which sheet a tap opens, the sphere's spoken name |
| `lib/ui/core/themes/app_spacing.dart` | ui | `AppSizes.animalFace`, `animalTile` (D132) |
| `lib/config/licences.dart`, `lib/main.dart` | config | the Fluent Emoji notice in the licence registry |
| `lib/l10n/app_en.arb` | l10n | `choosePicture`, `chooseAnimal`, `animalSheetTitle`, `animalFace` |
| `assets/avatars/*.jpg`, `assets/avatars/LICENSE.txt` | assets | 21 faces and the MIT notice |
| `tool/avatars/generate.sh`, `tool/avatars/fluent/` | tool | the build script, the 21 source PNGs and the licence |

## Types and signatures

```dart
enum AnimalFace { couple, bear, ..., octopus;
  String get asset;                                    // assets/avatars/<id>.jpg
  static List<AnimalFace> offeredFor(OccasionKind kind);
}

// PhotoRepository
Future<Result<String>> storeFace(AnimalFace face);

// CardEditorViewModel
Future<bool> chooseAnimal(AnimalFace face);

// photo_actions.dart
enum PhotoAction { photo, animal, remove }
Future<PhotoAction?> choosePhotoAction(BuildContext context,
    {required bool hasPhoto, required bool animals});

// animal_sheet.dart
Future<AnimalFace?> chooseAnimalFace(BuildContext context, List<AnimalFace> faces);
```

## Decisions

- **JPEG assets, not WebP or PNG.** A chosen face is copied as it is, so it must already be what a photo is: a JPEG at 588 px. That needs no image encoding at run time and no package (C1). The 21 faces come to about 280 KB, well inside FR-007.
- **The sphere's spoken name** becomes "Choose a photo or avatar" on cards that offer animals, because a tap no longer opens the picker directly (writing guide: a button says what will happen). "In memory" and Other keep "Choose a photo".
- **Raccoon and Octopus replace Unicorn and Turtle**, which face sideways in Fluent's art (FR-002); recorded in the spec's set.
- **The licence goes in through `LicenseRegistry`**, Flutter's own route into `showLicensePage`, from an asset copy of the upstream file, so the text is word for word (FR-009). Decision A36.
- **D132** records the sheet and the grid.

## Test plan

| Requirement or scenario | Test file | Test name |
|---|---|---|
| FR-001, FR-005, FR-012, S4 | `test/domain/models/animal_face_test.dart` | `'FR-001 there are 20 single animals and one couple'` and siblings |
| SC-002, FR-007 | `test/domain/models/animal_face_test.dart` | `'SC-002 the faces add less than 1 MB'` |
| FR-003 | `test/data/repositories/photos/photo_repository_test.dart` | `'S20 FR-003 an animal face is stored as a copy, like a photo'` |
| S1.5 | `test/ui/card_editor/view_models/card_editor_view_model_test.dart` | `'S20.1.5 Save keeps the last choice and removes the others'` |
| S1.1 to S1.7, S4, FR-004 | `test/ui/card_editor/widgets/card_editor_screen_test.dart` | group `'spec 020 animal faces'` |
| FR-011 | `test/ui/card_editor/widgets/card_editor_screen_test.dart` | story 5 and spec 018 photo tests, now through the sheet |
| S3, SC-003, FR-009 | `test/config/licences_test.dart` | `'SC-003 Open-source licences shows the Fluent Emoji notice word for word'` |
| S2 | no new test | the face is a photo file; the existing photo tests for each surface cover it |
| FR-010, SC-004, dark mode | [device checks](../../docs/guides/device-checks.md) section 3b | by hand |

## Risks

- Faces look soft: Fluent's 3D PNGs are 256 px and the face fills about 382 px of the 588 px picture, so they are scaled up about 1.5 times. On a phone the sphere shows them at 196 pt; the device check looks for blur. Fluent doesn't publish larger 3D bitmaps.
- A store listing or screenshot caption that names Microsoft would break FR-010; the release checklist reviewer checks it.
