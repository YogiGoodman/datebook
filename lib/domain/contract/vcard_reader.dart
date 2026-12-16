import 'package:datebook/domain/contract/content_lines.dart';
import 'package:datebook/domain/contract/entry_rules.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';

/// Reads vCard 2.1, 3.0 and 4.0: one card per birthday and per anniversary
/// (spec 012, [date and time guide](../../../docs/guides/date-and-time.md#import-and-export-formats)).
ImportPreview readVCard(String text, {required LocalDate today}) {
  final lines = unfoldLines(text);
  final cards = <PreviewCard>[];
  var skipped = 0;
  var found = false;
  var count = 0;
  List<ContentLine>? current;
  for (final raw in lines) {
    final line = ContentLine.parse(raw);
    if (line == null) continue;
    if (line.name == 'BEGIN' && line.value.toUpperCase() == 'VCARD') {
      current = [];
      found = true;
    } else if (line.name == 'END' && line.value.toUpperCase() == 'VCARD') {
      if (current != null) {
        final (made, left) = _card(current, today, ref: 'vcard-$count');
        count++;
        cards.addAll(made);
        skipped += left;
      }
      current = null;
    } else {
      current?.add(line);
    }
  }
  if (!found) return ImportPreview.unreadable;
  return ImportPreview(cards: cards, skipped: skipped);
}

(List<PreviewCard>, int) _card(
  List<ContentLine> lines,
  LocalDate today, {
  required String ref,
}) {
  final name = acceptName(_name(lines));
  final dates = <(OccasionKind, ContentLine)>[];
  final anniversaryGroups = {
    for (final line in lines)
      if (line.name == 'X-ABLABEL' &&
          line.group != null &&
          line.value.toLowerCase().contains('anniversary'))
        line.group,
  };
  for (final line in lines) {
    switch (line.name) {
      case 'BDAY':
        dates.add((OccasionKind.birthday, line));
      case 'ANNIVERSARY' || 'X-ANNIVERSARY' || 'X-MS-ANNIVERSARY':
        dates.add((OccasionKind.anniversary, line));
      case 'X-ABDATE' when anniversaryGroups.contains(line.group):
        dates.add((OccasionKind.anniversary, line));
    }
  }
  if (name == null) return (const [], dates.length);
  final cards = <PreviewCard>[];
  var skipped = 0;
  for (final (kind, line) in dates) {
    final date = _date(line, today);
    if (date == null) {
      skipped++;
      continue;
    }
    cards.add(
      PreviewCard(
        people: [PreviewPerson(name: name, ref: ref)],
        kind: kind,
        month: date.month,
        day: date.day,
        year: date.year,
      ),
    );
  }
  return (cards, skipped);
}

String? _name(List<ContentLine> lines) {
  for (final line in lines) {
    if (line.name == 'FN' && line.text.trim().isNotEmpty) return line.text;
  }
  for (final line in lines) {
    if (line.name != 'N') continue;
    final parts = splitUnescaped(line.decoded, ';');
    final family = parts.isNotEmpty ? parts[0] : '';
    final given = parts.length > 1 ? parts[1] : '';
    final joined = [given, family].where((p) => p.trim().isNotEmpty);
    if (joined.isNotEmpty) return joined.map(unescapeText).join(' ');
  }
  return null;
}

final _dateForm = RegExp(r'^(\d{4}|--)-?(\d{2})-?(\d{2})$');

({int month, int day, int? year})? _date(ContentLine line, LocalDate today) {
  if (line.params['VALUE']?.toLowerCase() == 'text') return null;
  final value = line.value.trim().split('T').first;
  final match = _dateForm.firstMatch(value);
  if (match == null) return null;
  final omitted = line.params['X-APPLE-OMIT-YEAR'];
  final yearText = match.group(1)!;
  final year = yearText == '--' || yearText == omitted
      ? null
      : int.parse(yearText);
  return acceptDate(
    month: int.parse(match.group(2)!),
    day: int.parse(match.group(3)!),
    year: year,
    today: today,
  );
}
