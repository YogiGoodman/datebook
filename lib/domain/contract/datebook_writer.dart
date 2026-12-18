import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:datebook/domain/contract/datebook_reader.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/models/occasion.dart';

/// A `.datebook` zip of `datebook.json` and `photos/`, at the newest
/// `formatVersion`, keeping every id (spec 013 story 1,
/// [data model](../../../docs/architecture/data-model.md#the-datebook-file)).
List<int> writeDatebook(ExportSet set) {
  final zip = Archive();
  final people = <Map<String, Object?>>[];
  for (final person in set.people) {
    final bytes = set.photos[person.id];
    final photo = bytes == null
        ? null
        : 'photos/${person.id}.${_extension(person.photoPath)}';
    if (photo != null) zip.addFile(ArchiveFile.bytes(photo, bytes!));
    people.add({
      'id': person.id,
      'name': person.name,
      'color': person.color.name,
      'photo': ?photo,
      'notes': ?person.notes,
      if (person.remindDayBefore) 'remindDayBefore': true,
    });
  }
  final occasions = <Map<String, Object?>>[];
  for (final card in set.cards) {
    final occasion = card.occasion;
    final bytes = occasion.kind == OccasionKind.anniversary
        ? set.photos[occasion.id]
        : null;
    final photo = bytes == null
        ? null
        : 'photos/${occasion.id}.${_extension(occasion.photoPath)}';
    if (photo != null) zip.addFile(ArchiveFile.bytes(photo, bytes!));
    occasions.add({
      'id': occasion.id,
      'kind': occasion.kind.name,
      'month': occasion.month,
      'day': occasion.day,
      'year': ?occasion.year,
      if (occasion.kind == OccasionKind.other) 'label': ?occasion.label,
      'photo': ?photo,
      'personIds': [for (final person in card.people) person.id],
    });
  }
  final json = {
    'format': 'datebook',
    'formatVersion': datebookFormatVersion,
    'appVersion': ?set.appVersion,
    'exportedAt': utcStamp(set.exportedAt),
    'people': people,
    'occasions': occasions,
    'circles': [
      for (final (:circle, :memberIds) in set.exportedCircles)
        {
          'id': circle.id,
          'name': circle.name,
          'color': circle.color.name,
          'memberIds': memberIds,
        },
    ],
  };
  zip.addFile(
    ArchiveFile.bytes(
      'datebook.json',
      utf8.encode(const JsonEncoder.withIndent('  ').convert(json)),
    ),
  );
  return ZipEncoder().encodeBytes(zip);
}

String _extension(String? path) {
  final dot = path?.lastIndexOf('.') ?? -1;
  return dot < 0 ? 'jpg' : path!.substring(dot + 1).toLowerCase();
}
