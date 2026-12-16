import 'package:datebook/domain/contract/content_lines.dart';
import 'package:datebook/domain/contract/entry_rules.dart';
import 'package:datebook/domain/contract/event_titles.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';

/// Reads iCalendar: one card per yearly all-day event, made from its summary
/// by [cardFromTitle] (spec 012 story 2.5,
/// [date and time guide](../../../docs/guides/date-and-time.md#import-and-export-formats)).
ImportPreview readICalendar(String text, {required LocalDate today}) {
  final cards = <PreviewCard>[];
  var skipped = 0;
  var found = false;
  List<ContentLine>? event;
  for (final raw in unfoldLines(text)) {
    final line = ContentLine.parse(raw);
    if (line == null) continue;
    final value = line.value.trim().toUpperCase();
    if (line.name == 'BEGIN' && value == 'VCALENDAR') found = true;
    if (line.name == 'BEGIN' && value == 'VEVENT') {
      event = [];
    } else if (line.name == 'END' && value == 'VEVENT') {
      final card = event == null ? null : _card(event, today);
      if (card == null) {
        skipped++;
      } else {
        cards.add(card);
      }
      event = null;
    } else {
      event?.add(line);
    }
  }
  if (!found) return ImportPreview.unreadable;
  return ImportPreview(cards: cards, skipped: skipped);
}

final _allDay = RegExp(r'^(\d{4})(\d{2})(\d{2})$');

PreviewCard? _card(List<ContentLine> lines, LocalDate today) {
  ContentLine? field(String name) =>
      lines.where((line) => line.name == name).firstOrNull;
  final start = field('DTSTART');
  final rule = _rule(field('RRULE')?.value ?? '');
  final titled = cardFromTitle(field('SUMMARY')?.text ?? '');
  final date = start == null ? null : _allDay.firstMatch(start.value.trim());
  if (date == null ||
      titled == null ||
      rule['FREQ'] != 'YEARLY' ||
      (rule['INTERVAL'] ?? '1') != '1') {
    return null;
  }
  final lastOfFebruary = rule['BYMONTH'] == '2' && rule['BYMONTHDAY'] == '-1';
  final year = int.parse(date.group(1)!);
  final accepted = acceptDate(
    month: lastOfFebruary ? 2 : int.parse(date.group(2)!),
    day: lastOfFebruary ? 29 : int.parse(date.group(3)!),
    // A start this year or later is a next occurrence, not when it began.
    year: year < today.year ? year : null,
    today: today,
  );
  if (accepted == null) return null;
  return PreviewCard(
    people: titled.people,
    kind: titled.kind,
    month: accepted.month,
    day: accepted.day,
    year: accepted.year,
    label: titled.label,
  );
}

Map<String, String> _rule(String value) => {
  for (final part in value.split(';'))
    if (part.contains('='))
      part.substring(0, part.indexOf('=')).toUpperCase(): part
          .substring(part.indexOf('=') + 1)
          .toUpperCase(),
};
