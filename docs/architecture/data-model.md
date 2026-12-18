# Data model

Everything Datebook stores lives in one SQLite database on the device, managed with [drift](https://drift.simonbinder.eu). This page is the contract for that database and for the `.datebook` export file. Changing either follows C3: never break the person's data.

## Concepts

- A **person** is someone whose dates you keep. A person alone is not a card.
- An **occasion** is one yearly date: a birthday, an anniversary, an "In memory" day, or another named day. **One occasion is one card** ([D70](../reference/ux-decision-log.md#decision-log)).
- An occasion belongs to **one or more people**. A shared anniversary is one occasion linked to two people and shows as one card, "Sam & Leah" ([pre-build review](../reference/pre-build-review.md)).
- A **circle** is an optional group of people. Circles sit beside cards, never under them. Someone who never groups anyone uses the same app with the circle tables empty ([v1 plan](../reference/v1-architecture-plan.md#data-model-circles-are-optional)).

```mermaid
erDiagram
  people ||--o{ occasion_people : "is on"
  occasions ||--|{ occasion_people : "belongs to"
  circles ||--o{ circle_members : has
  people ||--o{ circle_members : "is in"
```

## Tables

All ids are UUID version 4 strings, created on the device. Stable ids are what let a re-import update a card instead of duplicating it.

### people

| Column | Type | Rules |
|---|---|---|
| `id` | text, primary key | UUID v4 |
| `name` | text | Trimmed, 1 to 100 characters |
| `color` | text | One of `peach`, `coral`, `butter`, `sand`, `sage`, `mint`, `lagoon`, `sky`, `periwinkle`, `lilac`, `orchid`, `rose` ([D06](../reference/ux-decision-log.md#decision-log), D125). Stored by name, so new colours need no migration; an older app reading an unknown name in a `.datebook` falls back as for any unknown colour |
| `photo_path` | text, nullable | File name inside the app's photos folder, never an absolute path |
| `notes` | text, nullable | Up to 2,000 characters |
| `remind_day_before` | boolean, default false | The optional day-before nudge ([D68](../reference/ux-decision-log.md#decision-log)) |
| `contact_id` | text, nullable | The Contacts identifier a person was imported from, for Call and Message on the day; the number itself is never stored, and the id stays out of `.datebook` files (spec 012 FR-005). Added in schema version 2 |

### occasions

| Column | Type | Rules |
|---|---|---|
| `id` | text, primary key | UUID v4 |
| `kind` | text | `birthday`, `anniversary`, `memorial` ("In memory") or `other` |
| `month` | integer | 1 to 12 |
| `day` | integer | 1 to the longest length of that month (29 for February) |
| `year` | integer, nullable | The year it began, when known; 1800 to the current year |
| `label` | text, nullable | Required for `other` (for example "Name day"); null otherwise |
| `photo_path` | text, nullable | An anniversary's own photo, a file name inside the photos folder; null for every other kind ([spec 018](../../specs/018-anniversary-photo/spec.md)). Added in schema version 3 |

An occasion never stores an instant, a time or a time zone. See the [date and time guide](../guides/date-and-time.md).

### occasion_people

| Column | Type | Rules |
|---|---|---|
| `occasion_id` | text, references `occasions.id` on delete cascade | |
| `person_id` | text, references `people.id` on delete cascade | |
| `position` | integer | Display order of names on the card, from 0 |

Primary key `(occasion_id, person_id)`. Index on `person_id`. Every occasion has at least one row here; deleting a person deletes any occasion left with nobody, in the same transaction.

### circles

| Column | Type | Rules |
|---|---|---|
| `id` | text, primary key | UUID v4 |
| `name` | text | Trimmed, 1 to 40 characters |
| `color` | text | Same values as `people.color` |
| `position` | integer | Order in the circle stack, from 0 |

### circle_members

| Column | Type | Rules |
|---|---|---|
| `circle_id` | text, references `circles.id` on delete cascade | |
| `person_id` | text, references `people.id` on delete cascade | |
| `position` | integer | Order inside the circle, from 0 |

Primary key `(circle_id, person_id)`. Index on `person_id`. Deleting a circle deletes its memberships only, never its people.

### settings

One key and one value per row. Values are strings; the repository parses them and falls back to the default when a value is missing or unreadable.

| Key | Values | Default |
|---|---|---|
| `digest.enabled` | `true`, `false` | `true` |
| `digest.time` | `HH:mm`, 24-hour | `09:00` |
| `hint.pagingSeen` | `true`, `false` | `false` |
| `celebration.lastDay` | `YYYY-MM-DD`, the local day the balloons last rose (D131) | none |
| `notifications.explained` | `true`, `false` | `false` |

## Rules that keep the data sound

- Foreign keys are on (`PRAGMA foreign_keys = ON` before every open).
- Each use case is one transaction: saving a card writes the people, the occasion, its links and any circle membership together.
- Check constraints guard `month`, `day` and `kind`; the domain validates the rest before writing.
- Import never creates circles. A `.datebook` file that carries circles restores them.

## Where the file lives, and backup

- iOS: Application Support, which iCloud device backup includes and the system never purges ([D69](../reference/ux-decision-log.md#decision-log)).
- Android: the app's files directory, included in Auto Backup by `data_extraction_rules.xml` (Android 12 and later) and `backup_rules.xml` (earlier).
- Photos sit in a `photos/` folder beside the database, resized on save.

## Migrations

drift's [step-by-step migrations](https://drift.simonbinder.eu/migrations/step_by_step/) are the only way the schema changes.

1. Change the tables and bump `schemaVersion`.
2. Run `dart run drift_dev make-migrations`. It writes a JSON snapshot to `drift_schemas/` and generates the step code and a test scaffold.
3. Write the step and a test that opens a database at every earlier version, fills it with data, upgrades it and checks nothing was lost.

Schema version 1 is the first release. Version 2 adds `people.contact_id` (spec 012); its step adds the column, and the migration test checks a version 1 person keeps every field. Version 3 adds `occasions.photo_path` (spec 018), and the test checks a version 2 date keeps every field with no photo.

## The `.datebook` file

The export format is a public contract, treated like an API (C3).

- A `.datebook` file is a zip containing `datebook.json` and a `photos/` folder.
- Writers always write the newest `formatVersion`. Readers accept every version up to their own, accept fields they don't know (passing over them rather than refusing the file), and refuse a newer major version with a message that names the app version needed.
- Changes are additive only. A field is never renamed, re-typed or removed.

`formatVersion` 1 (the first release):

```json
{
  "format": "datebook",
  "formatVersion": 1,
  "appVersion": "1.0.0",
  "exportedAt": "2026-12-14T09:00:00Z",
  "people": [
    { "id": "6f1c…", "name": "Sam", "color": "sky", "photo": "photos/6f1c….jpg",
      "notes": "Likes jazz", "remindDayBefore": false },
    { "id": "a2d9…", "name": "Leah", "color": "rose" }
  ],
  "occasions": [
    { "id": "c41e…", "kind": "anniversary", "month": 6, "day": 14, "year": 2016,
      "photo": "photos/c41e….jpg", "personIds": ["6f1c…", "a2d9…"] },
    { "id": "9b70…", "kind": "birthday", "month": 2, "day": 29, "personIds": ["6f1c…"] }
  ],
  "circles": [
    { "id": "e8a3…", "name": "Family", "color": "peach", "memberIds": ["6f1c…"] }
  ]
}
```

- `exportedAt` is the only instant in the file, written in UTC with a `Z`.
- `appVersion` is the Datebook version that wrote the file, so a reader too old for it can say which version it needs.
- `appVersion`, `circles`, `photo`, `notes`, `year`, `label` and `remindDayBefore` are optional. An occasion's `photo` is read only on an anniversary; it was added within version 1 by spec 018, so older readers pass over it ([A35](decisions.md#a35-an-anniversarys-photo-stays-in-formatversion-1)). A missing list reads as empty, and a missing flag reads as its default.
- Re-importing matches on `id`: a known id updates the card, an unknown id adds one, and a likely duplicate (same name and same date under a different id) starts unticked in the preview.

The pre-build review called this shape `formatVersion 2`, because the v1 plan's nested format came first. That earlier format never shipped, so the first released shape is version 1 ([decision A9](decisions.md#a9-first-released-file-format-is-formatversion-1)).
