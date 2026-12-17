import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:datebook/domain/contract/entry_rules.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';

/// The newest `formatVersion` this app reads
/// ([data model](../../../docs/architecture/data-model.md#the-datebook-file)).
const datebookFormatVersion = 1;

/// Reads a `.datebook` zip: people, dates, circles and photos, with their
/// ids, so a re-import updates cards (spec 012 stories 2.2 to 2.4, C3).
/// Fields it doesn't know are ignored, never refused.
ImportPreview readDatebook(List<int> bytes, {required LocalDate today}) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } on Object {
    return ImportPreview.unreadable;
  }
  final json = zip.findFile('datebook.json');
  final Object? root;
  try {
    root = json == null ? null : jsonDecode(utf8.decode(json.content));
  } on FormatException {
    return ImportPreview.unreadable;
  }
  if (root is! Map<String, Object?> || root['format'] != 'datebook') {
    return ImportPreview.unreadable;
  }
  final version = root['formatVersion'];
  if (version is! int) return ImportPreview.unreadable;
  if (version > datebookFormatVersion) {
    return ImportPreview(
      problem: ImportProblem.newerVersion,
      appVersion: root['appVersion'] as String?,
    );
  }

  final people = <String, PreviewPerson>{};
  final photos = <String, List<int>>{};
  for (final entry in _list(root['people'])) {
    final id = entry['id'];
    final name = acceptName(entry['name'] as String?);
    if (id is! String || name == null) continue;
    final photo = entry['photo'];
    final file = photo is String ? zip.findFile(photo) : null;
    if (file != null) photos[photo as String] = file.content;
    people[id] = PreviewPerson(
      id: id,
      name: name,
      color: _color(entry['color']),
      photo: file == null ? null : photo as String,
      notes: entry['notes'] as String?,
      remindDayBefore: entry['remindDayBefore'] == true,
    );
  }

  final cards = <PreviewCard>[];
  var skipped = 0;
  for (final entry in _list(root['occasions'])) {
    final card = _card(entry, people, today, zip, photos);
    if (card == null) {
      skipped++;
    } else {
      cards.add(card);
    }
  }

  final circles = [
    for (final entry in _list(root['circles']))
      if ((entry['id'], acceptName(entry['name'] as String?)) case (
        final String id,
        final String name,
      ))
        PreviewCircle(
          id: id,
          name: name,
          color: _color(entry['color']) ?? CardColor.peach,
          memberIds: [
            for (final member in entry['memberIds'] as List? ?? const [])
              if (member is String && people.containsKey(member)) member,
          ],
        ),
  ];
  return ImportPreview(
    cards: cards,
    circles: circles,
    photos: photos,
    skipped: skipped,
  );
}

PreviewCard? _card(
  Map<String, Object?> entry,
  Map<String, PreviewPerson> people,
  LocalDate today,
  Archive zip,
  Map<String, List<int>> photos,
) {
  final kind = OccasionKind.values
      .where((k) => k.name == entry['kind'])
      .firstOrNull;
  final (id, month, day) = (entry['id'], entry['month'], entry['day']);
  final members = [
    for (final personId in entry['personIds'] as List? ?? const [])
      ?people[personId],
  ];
  final label = entry['label'] as String?;
  if (kind == null ||
      id is! String ||
      month is! int ||
      day is! int ||
      members.isEmpty ||
      (kind == OccasionKind.other && (label == null || label.trim().isEmpty))) {
    return null;
  }
  final year = entry['year'];
  final date = acceptDate(
    month: month,
    day: day,
    year: year is int ? year : null,
    today: today,
  );
  if (date == null) return null;
  final photo = entry['photo'];
  final file = kind == OccasionKind.anniversary && photo is String
      ? zip.findFile(photo)
      : null;
  if (file != null) photos[photo as String] = file.content;
  return PreviewCard(
    occasionId: id,
    people: members,
    kind: kind,
    month: date.month,
    day: date.day,
    year: date.year,
    label: kind == OccasionKind.other ? label!.trim() : null,
    photo: file == null ? null : photo as String,
  );
}

CardColor? _color(Object? name) =>
    CardColor.values.where((c) => c.name == name).firstOrNull;

/// A missing list reads as empty (the data model's rule for circles).
Iterable<Map<String, Object?>> _list(Object? value) =>
    value is List ? value.whereType<Map<String, Object?>>() : const [];
