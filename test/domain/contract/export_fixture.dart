import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';

import '../../../testing/builders/builders.dart';

const exportToday = LocalDate(2026, 12, 17);

final sam = aPerson(id: 'p-sam', name: 'Sam', color: CardColor.sky).copyWith(
  photoPath: 'photos/p-sam.png',
  notes: 'Likes jazz, and "blue" notes',
  remindDayBefore: true,
);
final leah = aPerson(id: 'p-leah', name: 'Leah', color: CardColor.rose);
final grandad = aPerson(id: 'p-grandad', name: 'Grandad');
final zoe = aPerson(id: 'p-zoe', name: 'Zoë Ångström-Ñuñez, the 3rd');

OccasionCard card(Occasion occasion, List<Person> people) =>
    OccasionCard(occasion: occasion, people: people);

/// A birthday with a year, one leap day with no year, a couple's
/// anniversary, an "In memory" day, an other day and a long name.
ExportSet exportSet({DateTime? at}) => ExportSet(
  cards: [
    card(anOccasion(id: 'o-sam', month: 12, day: 10, year: 1966), [sam]),
    card(anOccasion(id: 'o-leap', month: 2, day: 29, year: null), [leah]),
    card(
      anOccasion(
        id: 'o-wed',
        kind: OccasionKind.anniversary,
        month: 6,
        day: 14,
        year: 2016,
      ).copyWith(photoPath: 'us.jpeg'),
      [sam, leah],
    ),
    card(
      anOccasion(
        id: 'o-gd',
        kind: OccasionKind.memorial,
        month: 3,
        day: 1,
        year: null,
      ),
      [grandad],
    ),
    card(
      anOccasion(
        id: 'o-grad',
        kind: OccasionKind.other,
        month: 7,
        day: 4,
        year: 2020,
        label: 'Graduation',
      ),
      [sam],
    ),
    card(anOccasion(id: 'o-zoe', month: 1, day: 5, year: null), [zoe]),
  ],
  circles: [
    (
      circle: aCircle(id: 'c-fam', name: 'Family'),
      memberIds: ['p-sam', 'p-leah'],
    ),
    (circle: aCircle(id: 'c-work', name: 'Work, old'), memberIds: ['p-sam']),
    (circle: aCircle(id: 'c-empty', name: 'Gone'), memberIds: ['p-none']),
  ],
  photos: {
    'p-sam': [1, 2, 3, 4],
    'o-wed': [5, 6],
  },
  exportedAt: at ?? DateTime.utc(2026, 12, 17, 9, 30, 5),
  today: exportToday,
  appVersion: '1.0.0',
);
