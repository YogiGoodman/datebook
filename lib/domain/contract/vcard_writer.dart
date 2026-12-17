import 'package:datebook/domain/contract/content_lines.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';

/// One vCard 4 per person with their birthday and anniversaries, `--MMDD`
/// for a date with no year (spec 013 story 2.1, RFC 6350). "In memory" and
/// other days have no vCard field and are left out ([vCardLeavesOut]).
String writeVCard(ExportSet set) {
  final out = StringBuffer();
  for (final person in set.people) {
    final dates = [
      for (final card in set.cards)
        if (_inVCard(card) && card.people.any((p) => p.id == person.id)) card,
    ];
    if (dates.isEmpty) continue;
    final name = escapeText(person.name);
    for (final line in [
      'BEGIN:VCARD',
      'VERSION:4.0',
      'UID:${escapeText(person.id)}',
      'FN:$name',
      'N:;$name;;;',
      for (final card in dates)
        '${card.occasion.kind == OccasionKind.birthday ? 'BDAY' : 'ANNIVERSARY'}'
            ':${_date(card)}',
      'END:VCARD',
    ]) {
      out.write('${foldLine(line)}\r\n');
    }
  }
  return out.toString();
}

/// How many of [cards] a vCard file can't carry.
int vCardLeavesOut(Iterable<OccasionCard> cards) =>
    cards.where((card) => !_inVCard(card)).length;

bool _inVCard(OccasionCard card) =>
    card.occasion.kind == OccasionKind.birthday ||
    card.occasion.kind == OccasionKind.anniversary;

String _date(OccasionCard card) {
  final OccasionCard(:occasion) = card;
  final monthDay =
      '${occasion.month.toString().padLeft(2, '0')}'
      '${occasion.day.toString().padLeft(2, '0')}';
  return occasion.year == null
      ? '--$monthDay'
      : '${occasion.year.toString().padLeft(4, '0')}$monthDay';
}
