import 'package:datebook/domain/contract/content_lines.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/dates/date_rules.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';

/// One yearly all-day event per date, titled so spec 012's title rule reads
/// it back, with `BYMONTH=2;BYMONTHDAY=-1` for 29 February (spec 013 story
/// 2.2, RFC 5545 §3.3.10).
String writeICalendar(ExportSet set) {
  final stamp = utcStamp(set.exportedAt)
      .replaceAll('-', '')
      .replaceAll(':', '');
  final lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Datebook//Datebook//EN',
    'CALSCALE:GREGORIAN',
    for (final card in set.cards) ...[
      'BEGIN:VEVENT',
      'UID:${escapeText(card.occasion.id)}@datebook',
      'DTSTAMP:$stamp',
      'DTSTART;VALUE=DATE:${_start(card, set)}',
      if (card.occasion.month == 2 && card.occasion.day == 29)
        'RRULE:FREQ=YEARLY;BYMONTH=2;BYMONTHDAY=-1'
      else
        'RRULE:FREQ=YEARLY',
      'SUMMARY:${escapeText(eventTitle(card))}',
      'TRANSP:TRANSPARENT',
      'END:VEVENT',
    ],
    'END:VCALENDAR',
  ];
  return lines.map((line) => '${foldLine(line)}\r\n').join();
}

/// "Mum's birthday", "Sam & Leah's anniversary", "In memory of Grandad",
/// "Sam's Graduation".
String eventTitle(OccasionCard card) {
  final names = namesOf(card);
  return switch (card.occasion.kind) {
    OccasionKind.birthday => "$names's birthday",
    OccasionKind.anniversary => "$names's anniversary",
    OccasionKind.memorial => 'In memory of $names',
    OccasionKind.other => "$names's ${card.occasion.label ?? ''}".trim(),
  };
}

/// The first occurrence when the year is known, else the next from today.
String _start(OccasionCard card, ExportSet set) {
  final OccasionCard(:occasion) = card;
  final date = occasion.year == null
      ? nextOccurrence(occasion.month, occasion.day, set.today)
      : occurrenceInYear(occasion.year!, occasion.month, occasion.day);
  return '${date.year.toString().padLeft(4, '0')}'
      '${date.month.toString().padLeft(2, '0')}'
      '${date.day.toString().padLeft(2, '0')}';
}
