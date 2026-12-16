import 'dart:convert';

import 'package:datebook/domain/contract/csv_reader.dart';
import 'package:datebook/domain/contract/datebook_reader.dart';
import 'package:datebook/domain/contract/ics_reader.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/contract/vcard_reader.dart';
import 'package:datebook/domain/dates/local_date.dart';

/// A file to import: its name, for its kind, and its bytes.
typedef PickedFile = ({String name, List<int> bytes});

/// Reads a file by its extension: `.datebook`, `.vcf`, `.ics` or `.csv`
/// (spec 012 story 2.1); anything else is unreadable.
ImportPreview readImportFile(
  String name,
  List<int> bytes, {
  required LocalDate today,
  required bool dayFirst,
}) {
  final dot = name.lastIndexOf('.');
  final extension = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  String text() => utf8.decode(bytes, allowMalformed: true);
  return switch (extension) {
    'datebook' => readDatebook(bytes, today: today),
    'vcf' || 'vcard' => readVCard(text(), today: today),
    'ics' || 'ical' => readICalendar(text(), today: today),
    'csv' || 'txt' => readCsv(text(), today: today, dayFirst: dayFirst),
    _ => ImportPreview.unreadable,
  };
}
