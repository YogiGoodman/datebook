import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/models/occasion_card.dart';

/// One row per date with `name, kind, date, label, circles`, dates as
/// `YYYY-MM-DD` or `--MM-DD`, and a byte-order mark so Excel reads UTF-8
/// (spec 013 story 2.3).
String writeCsv(ExportSet set) {
  final circlesOf = <String, List<String>>{};
  for (final (:circle, :memberIds) in set.exportedCircles) {
    for (final id in memberIds) {
      (circlesOf[id] ??= []).add(circle.name);
    }
  }
  final rows = [
    ['name', 'kind', 'date', 'label', 'circles'],
    for (final card in set.cards)
      [
        namesOf(card),
        card.occasion.kind.name,
        _date(card),
        card.occasion.label ?? '',
        {for (final person in card.people) ...?circlesOf[person.id]}.join('; '),
      ],
  ];
  return '\u{FEFF}${rows.map((row) => '${row.map(_field).join(',')}\r\n').join()}';
}

String _field(String value) => value.contains(RegExp('[",;\r\n]'))
    ? '"${value.replaceAll('"', '""')}"'
    : value;

String _date(OccasionCard card) {
  final OccasionCard(:occasion) = card;
  final monthDay =
      '${occasion.month.toString().padLeft(2, '0')}-'
      '${occasion.day.toString().padLeft(2, '0')}';
  return occasion.year == null
      ? '--$monthDay'
      : '${occasion.year.toString().padLeft(4, '0')}-$monthDay';
}
