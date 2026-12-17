import 'package:datebook/domain/contract/event_titles.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

(String, OccasionKind, String?) read(String title) {
  final card = cardFromTitle(title)!;
  return (
    [for (final p in card.people) p.name].join(' | '),
    card.kind,
    card.label,
  );
}

void main() {
  test("S3.1 Mum's birthday and Sam & Leah's anniversary", () {
    expect(read("Mum's birthday"), ('Mum', OccasionKind.birthday, null));
    expect(read('Priya’s Birthday'), ('Priya', OccasionKind.birthday, null));
    expect(read('Ann Lee birthday'), ('Ann Lee', OccasionKind.birthday, null));
    expect(read("Sam & Leah's anniversary"), (
      'Sam | Leah',
      OccasionKind.anniversary,
      null,
    ));
    expect(read('Mum and Dad’s anniversary'), (
      'Mum | Dad',
      OccasionKind.anniversary,
      null,
    ));
  });

  test('S3.1 any other title is an other card named and labelled by it', () {
    expect(read('Grandad name day'), (
      'Grandad name day',
      OccasionKind.other,
      'Grandad name day',
    ));
    expect(read('Birthday'), ('Birthday', OccasionKind.other, 'Birthday'));
    expect(cardFromTitle('  '), isNull);
  });

  test('013 In memory of is a memorial', () {
    expect(read('In memory of Grandad'), (
      'Grandad',
      OccasionKind.memorial,
      null,
    ));
    expect(read('in memory of Ann & Bob'), (
      'Ann | Bob',
      OccasionKind.memorial,
      null,
    ));
  });
}
