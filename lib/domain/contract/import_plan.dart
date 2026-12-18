import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/domain/search/fold.dart';

/// Who a preview person is: their id, a reader's ref, or else their name.
String personKey(PreviewPerson person) =>
    person.id ?? person.ref ?? 'name:${fold(person.name)}';

/// Each preview person's colour: their own from a `.datebook` file, else
/// the one fewest people have, in the preview's order, so the preview shows
/// the colours that will be saved (spec 007 FR-003).
Map<String, CardColor> previewColors(
  ImportPreview preview,
  Iterable<CardColor> peopleColors,
) {
  final taken = [...peopleColors];
  final colors = <String, CardColor>{};
  for (final card in preview.cards) {
    for (final person in card.people) {
      colors.putIfAbsent(personKey(person), () {
        final color = person.color ?? leastUsedColor(taken);
        taken.add(color);
        return color;
      });
    }
  }
  return colors;
}

/// The cards and circles to write for the [picked] preview cards (spec 012
/// story 1.3). Ids from a `.datebook` file are kept; everyone else gets a
/// new id from [newId] and their [previewColors] colour.
/// [photoNames] maps a photo's path in the file to its stored file name.
/// People from other sources take [remindByDefault] (C11, A34).
({
  List<OccasionCard> cards,
  List<({Circle circle, List<String> memberIds})> circles,
})
planImport(
  ImportPreview preview,
  List<PreviewCard> picked, {
  required Iterable<CardColor> peopleColors,
  required List<Circle> existingCircles,
  required String Function() newId,
  Map<String, String> photoNames = const {},
  bool remindByDefault = false,
}) {
  final colors = previewColors(preview, peopleColors);
  final people = <String, Person>{};
  Person personFor(PreviewPerson from) {
    final key = personKey(from);
    return people.putIfAbsent(key, () {
      return Person(
        id: from.id ?? newId(),
        name: from.name,
        color: colors[key]!,
        photoPath: from.photo == null ? null : photoNames[from.photo],
        notes: from.notes,
        // A Datebook file says for itself; other sources take the default.
        remindDayBefore: from.id == null
            ? remindByDefault
            : from.remindDayBefore,
        contactId: from.contactId,
      );
    });
  }

  final cards = [
    for (final card in picked)
      OccasionCard(
        occasion: Occasion(
          id: card.occasionId ?? newId(),
          kind: card.kind,
          month: card.month,
          day: card.day,
          year: card.year,
          label: card.label,
          photoPath: card.photo == null ? null : photoNames[card.photo],
        ),
        people: [for (final person in card.people) personFor(person)],
      ),
  ];

  final written = {for (final person in people.values) person.id};
  var next = existingCircles.fold(
    0,
    (top, circle) => circle.position >= top ? circle.position + 1 : top,
  );
  final circles = [
    for (final circle in preview.circles)
      if (circle.memberIds.any(written.contains))
        (
          circle: Circle(
            id: circle.id,
            name: circle.name,
            color: circle.color,
            position:
                existingCircles
                    .where((c) => c.id == circle.id)
                    .firstOrNull
                    ?.position ??
                next++,
          ),
          memberIds: [
            for (final id in circle.memberIds)
              if (written.contains(id)) id,
          ],
        ),
  ];
  return (cards: cards, circles: circles);
}
