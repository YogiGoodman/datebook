import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';

/// A circle with the ids of its people.
typedef ExportCircle = ({Circle circle, List<String> memberIds});

/// The formats Datebook writes (spec 013).
enum ExportFormat {
  datebook('datebook'),
  vCard('vcf'),
  iCalendar('ics'),
  csv('csv');

  const ExportFormat(this.extension);

  final String extension;
}

/// The cards a person ticked, and what each writer needs with them.
final class ExportSet {
  const ExportSet({
    required this.cards,
    required this.exportedAt,
    required this.today,
    this.circles = const [],
    this.photos = const {},
    this.appVersion,
  });

  final List<OccasionCard> cards;

  /// Every circle; a writer keeps only the exported people in each.
  final List<ExportCircle> circles;

  /// Photo bytes by person id, and an anniversary's own by occasion id.
  final Map<String, List<int>> photos;

  /// Written in UTC with `Z`, the only instant Datebook writes (FR-002).
  final DateTime exportedAt;
  final LocalDate today;
  final String? appVersion;

  /// Each card's people once, in card order.
  List<Person> get people {
    final seen = <String, Person>{};
    for (final card in cards) {
      for (final person in card.people) {
        seen.putIfAbsent(person.id, () => person);
      }
    }
    return seen.values.toList();
  }

  /// The circles that still have exported people, with only those people.
  List<ExportCircle> get exportedCircles {
    final ids = {for (final person in people) person.id};
    return [
      for (final (:circle, :memberIds) in circles)
        if (memberIds.where(ids.contains).toList() case final kept
            when kept.isNotEmpty)
          (circle: circle, memberIds: kept),
    ];
  }

  /// The name a file is shared as: `datebook-2026-12-17.vcf`.
  String fileName(ExportFormat format) =>
      'datebook-${today.year.toString().padLeft(4, '0')}-'
      '${_two(today.month)}-${_two(today.day)}.${format.extension}';
}

String _two(int value) => value.toString().padLeft(2, '0');

/// `2026-12-14T09:00:00Z`.
String utcStamp(DateTime instant) {
  final utc = instant.toUtc();
  return '${utc.year.toString().padLeft(4, '0')}-${_two(utc.month)}-'
      '${_two(utc.day)}T${_two(utc.hour)}:${_two(utc.minute)}:'
      '${_two(utc.second)}Z';
}

/// The names on a card as one line: "Sam & Leah".
String namesOf(OccasionCard card) =>
    card.people.map((person) => person.name).join(' & ');
