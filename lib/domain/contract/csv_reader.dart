import 'package:datebook/domain/contract/entry_rules.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';

/// Reads the CSV spec 013 writes (`name, kind, date, label, circles`), as
/// Excel, Numbers and Google Sheets save it again: any column order, commas
/// or semicolons, a byte-order mark, quoted fields, and dates rewritten in
/// the region's order, which [dayFirst] gives (spec 012). Circles are
/// ignored (D49).
ImportPreview readCsv(
  String text, {
  required LocalDate today,
  required bool dayFirst,
}) {
  final rows = _rows(text.replaceFirst('﻿', ''));
  if (rows.isEmpty) return ImportPreview.unreadable;
  final header = [for (final cell in rows.first) cell.trim().toLowerCase()];
  final name = header.indexOf('name');
  final date = header.indexOf('date');
  final kind = header.indexOf('kind');
  final label = header.indexOf('label');
  if (name < 0 || date < 0) return ImportPreview.unreadable;

  String? cell(List<String> row, int index) =>
      index >= 0 && index < row.length ? row[index].trim() : null;
  final cards = <PreviewCard>[];
  var skipped = 0;
  for (final row in rows.skip(1)) {
    if (row.every((c) => c.trim().isEmpty)) continue;
    final person = acceptName(cell(row, name));
    final parsed = _date(cell(row, date) ?? '', today, dayFirst: dayFirst);
    final rowLabel = cell(row, label);
    final occasionKind = _kind(
      cell(row, kind),
      hasLabel: rowLabel != null && rowLabel.isNotEmpty,
    );
    final card = person == null || parsed == null || occasionKind == null
        ? null
        : PreviewCard(
            people: _people(person, occasionKind),
            kind: occasionKind,
            month: parsed.month,
            day: parsed.day,
            year: parsed.year,
            label: occasionKind == OccasionKind.other ? rowLabel : null,
          );
    if (card == null) {
      skipped++;
    } else {
      cards.add(card);
    }
  }
  return ImportPreview(cards: cards, skipped: skipped);
}

OccasionKind? _kind(String? raw, {required bool hasLabel}) =>
    switch (raw?.toLowerCase().replaceAll(' ', '')) {
      null || '' => hasLabel ? OccasionKind.other : OccasionKind.birthday,
      'birthday' => OccasionKind.birthday,
      'anniversary' => OccasionKind.anniversary,
      'memorial' || 'inmemory' => OccasionKind.memorial,
      'other' => hasLabel ? OccasionKind.other : null,
      _ => null,
    };

final _iso = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$');
final _noYear = RegExp(r'^--(\d{1,2})-?(\d{1,2})$');
final _regional = RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{2}|\d{4})$');

({int month, int day, int? year})? _date(
  String raw,
  LocalDate today, {
  required bool dayFirst,
}) {
  final value = raw.split(RegExp('[T ]')).first;
  int n(Match m, int group) => int.parse(m.group(group)!);
  if (_iso.firstMatch(value) case final m?) {
    return acceptDate(
      month: n(m, 2),
      day: n(m, 3),
      year: n(m, 1),
      today: today,
    );
  }
  if (_noYear.firstMatch(value) case final m?) {
    return acceptDate(month: n(m, 1), day: n(m, 2), today: today);
  }
  if (_regional.firstMatch(value) case final m?) {
    var year = n(m, 3);
    if (m.group(3)!.length == 2) {
      final century = today.year ~/ 100 * 100;
      year += year <= today.year % 100 ? century : century - 100;
    }
    return acceptDate(
      month: dayFirst ? n(m, 2) : n(m, 1),
      day: dayFirst ? n(m, 1) : n(m, 2),
      year: year,
      today: today,
    );
  }
  return null;
}

/// RFC 4180 rows, split on whichever of comma, semicolon or tab the header
/// uses most.
List<List<String>> _rows(String text) {
  final firstLine = text.split('\n').first;
  final separator = [',', ';', '\t'].reduce(
    (best, s) =>
        s.allMatches(firstLine).length > best.allMatches(firstLine).length
        ? s
        : best,
  );
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (quoted) {
      if (char == '"' && i + 1 < text.length && text[i + 1] == '"') {
        cell.write('"');
        i++;
      } else if (char == '"') {
        quoted = false;
      } else {
        cell.write(char);
      }
    } else if (char == '"') {
      quoted = true;
    } else if (char == separator) {
      row.add(cell.toString());
      cell.clear();
    } else if (char == '\n' || char == '\r') {
      if (char == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      rows.add(row);
      row = [];
    } else {
      cell.write(char);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) rows.add(row..add(cell.toString()));
  return rows;
}

final _pair = RegExp(r'\s+&\s+');

/// "Sam & Leah" on an anniversary is the couple, as spec 013 writes it.
List<PreviewPerson> _people(String name, OccasionKind kind) {
  final names = name.split(_pair);
  if (kind == OccasionKind.anniversary && names.length == 2) {
    final both = [for (final part in names) acceptName(part)];
    if (both case [final String first, final String second]) {
      return [PreviewPerson(name: first), PreviewPerson(name: second)];
    }
  }
  return [PreviewPerson(name: name)];
}
