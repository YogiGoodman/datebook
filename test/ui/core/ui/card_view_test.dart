import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/builders/builders.dart';

void main() {
  Upcoming entry(List<Person> people) => Upcoming(
    card: OccasionCard(occasion: anOccasion(), people: people),
    on: const LocalDate(2027, 12, 10),
    daysAway: 3,
  );

  final mum = aPerson(name: 'Mum').copyWith(photoPath: 'mum.jpg');

  test('S5.1 a card for one person shows their photo from the folder', () {
    expect(
      CardView.from(entry([mum]), const {}, photosDirectory: '/p').photo,
      '/p/mum.jpg',
    );
  });

  test('no photo, no folder, or two people show initials', () {
    expect(
      CardView.from(entry([aPerson()]), const {}, photosDirectory: '/p').photo,
      isNull,
    );
    expect(CardView.from(entry([mum]), const {}).photo, isNull);
    expect(
      CardView.from(
        entry([mum, aPerson(name: 'Dad')]),
        const {},
        photosDirectory: '/p',
      ).photo,
      isNull,
    );
  });
}
