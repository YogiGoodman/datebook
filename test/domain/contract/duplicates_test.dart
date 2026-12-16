import 'package:datebook/domain/contract/duplicates.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/builders/builders.dart';

void main() {
  final existing = [
    OccasionCard(
      occasion: anOccasion(id: 'o-zoe', month: 9, day: 13, year: null),
      people: [aPerson(id: 'p-zoe', name: 'Zoë Priest')],
    ),
  ];
  PreviewCard card(
    String name, {
    int day = 13,
    String? id,
    OccasionKind kind = OccasionKind.birthday,
  }) => PreviewCard(
    people: [PreviewPerson(name: name)],
    kind: kind,
    month: 9,
    day: day,
    occasionId: id,
  );

  test('same kind, date and folded name is a likely duplicate', () {
    expect(
      matchPreview([
        card('zoe priest '),
        card('Zoë Priest', day: 14),
        card('Zoë Priest', kind: OccasionKind.anniversary),
        card('Someone else', id: 'o-zoe'),
      ], existing),
      [
        PreviewMatch.likelyDuplicate,
        PreviewMatch.fresh,
        PreviewMatch.fresh,
        PreviewMatch.updates,
      ],
    );
  });
}
