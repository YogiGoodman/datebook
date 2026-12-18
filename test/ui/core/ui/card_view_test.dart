import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/builders/builders.dart';

void main() {
  Upcoming entry(List<Person> people, [Occasion? occasion]) => Upcoming(
    card: OccasionCard(occasion: occasion ?? anOccasion(), people: people),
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

  group('spec 018', () {
    final dad = aPerson(name: 'Dad').copyWith(photoPath: 'dad.jpg');
    final anniversary = anOccasion(kind: OccasionKind.anniversary);

    test("S1.4 an anniversary shows its own photo, never a partner's", () {
      expect(
        CardView.from(
          entry([mum, dad], anniversary.copyWith(photoPath: 'us.jpg')),
          const {},
          photosDirectory: '/p',
        ).photo,
        '/p/us.jpg',
      );
      expect(
        CardView.from(
          entry([mum], anniversary),
          const {},
          photosDirectory: '/p',
        ).photo,
        isNull,
      );
    });

    test("FR-003 a birthday never shows an occasion's photo", () {
      expect(
        CardView.from(
          entry([mum], anOccasion().copyWith(photoPath: 'us.jpg')),
          const {},
          photosDirectory: '/p',
        ).photo,
        '/p/mum.jpg',
      );
    });
  });
}
