import 'package:datebook/domain/contract/entry_rules.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/models/occasion.dart';

final _titled = RegExp(
  r"^(.+?)(?:['’]s?)?\s+(birthday|anniversary)$",
  caseSensitive: false,
);
final _memory = RegExp(r'^in memory of\s+(.+)$', caseSensitive: false);
final _pair = RegExp(r'\s+(?:&|and)\s+', caseSensitive: false);

/// A calendar event's card from its title: "Mum's birthday" is Mum's
/// birthday, "Sam & Leah's anniversary" their shared anniversary, "In
/// memory of Grandad" his day of remembrance (spec 013), and any
/// other title an "other" card named and labelled by it (spec 012 story 3).
/// Null when the title can't be a name.
({List<PreviewPerson> people, OccasionKind kind, String? label})? cardFromTitle(
  String title,
) {
  final whole = acceptName(title);
  if (whole == null) return null;
  if (_memory.firstMatch(whole) case final match?) {
    final people = _people(match.group(1)!.split(_pair));
    if (people.isNotEmpty && people.length <= 2) {
      return (people: people, kind: OccasionKind.memorial, label: null);
    }
  }
  if (_titled.firstMatch(whole) case final match?) {
    final kind = match.group(2)!.toLowerCase() == 'birthday'
        ? OccasionKind.birthday
        : OccasionKind.anniversary;
    final names = kind == OccasionKind.anniversary
        ? match.group(1)!.split(_pair)
        : [match.group(1)!];
    final people = _people(names);
    if (people.isNotEmpty && people.length <= 2) {
      return (people: people, kind: kind, label: null);
    }
  }
  return (
    people: [PreviewPerson(name: whole)],
    kind: OccasionKind.other,
    label: whole,
  );
}

List<PreviewPerson> _people(List<String> names) => [
  for (final name in names)
    if (acceptName(name) case final accepted?) PreviewPerson(name: accepted),
];
