import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/builders/builders.dart';

OccasionCard card(
  List<String> names, {
  required int month,
  required int day,
  int? year,
  OccasionKind kind = OccasionKind.birthday,
  String? id,
}) => OccasionCard(
  occasion: anOccasion(id: id, kind: kind, month: month, day: day, year: year),
  people: [for (final name in names) aPerson(name: name)],
);

List<String> namesIn(List<Upcoming> entries) => [
  for (final entry in entries)
    entry.card.people.map((person) => person.name).join(' & '),
];

void main() {
  const newYear = LocalDate(2027, 1, 1);

  test('S1.1 the soonest date comes first', () {
    final entries = upcoming([
      card(['Mum'], month: 1, day: 10),
      card(['Sam'], month: 1, day: 3),
    ], newYear);

    expect(namesIn(entries), ['Sam', 'Mum']);
    expect(entries.map((entry) => entry.daysAway), [2, 9]);
  });

  test('S1.2 a date today is in front, zero days away', () {
    final entries = upcoming([
      card(['Sam'], month: 1, day: 3),
      card(['Mum'], month: 1, day: 1),
    ], newYear);

    expect(namesIn(entries).first, 'Mum');
    expect(entries.first.daysAway, 0);
  });

  test('FR-004 a date already past this year comes last, next year', () {
    final entries = upcoming([
      card(['Ana'], month: 12, day: 31),
      card(['Ben'], month: 12, day: 20),
    ], const LocalDate(2026, 12, 25));

    expect(namesIn(entries), ['Ana', 'Ben']);
    expect(entries.last.on, const LocalDate(2027, 12, 20));
    expect(entries.last.daysAway, 360);
  });

  test('FR-004 the same day is ordered by names, ignoring case', () {
    final entries = upcoming([
      card(['zoe'], month: 2, day: 2),
      card(['Adam'], month: 2, day: 2),
      card(['Mia'], month: 2, day: 2),
    ], newYear);

    expect(namesIn(entries), ['Adam', 'Mia', 'zoe']);
  });

  test('FR-004 the same names on the same day are ordered by id', () {
    final entries = upcoming([
      card(['Mum'], month: 2, day: 2, id: 'b'),
      card(['Mum'], month: 2, day: 2, id: 'a'),
    ], newYear);

    expect(entries.map((entry) => entry.card.occasion.id), ['a', 'b']);
  });

  test('S1.4 a shared anniversary counts its years', () {
    final entries = upcoming([
      card(
        ['Sam', 'Leah'],
        month: 6,
        day: 1,
        year: 2017,
        kind: OccasionKind.anniversary,
      ),
    ], newYear);

    expect(entries.single.count, 10);
  });

  test('S1.5 an "In memory" day has no count', () {
    final entries = upcoming([
      card(['Gran'], month: 3, day: 1, year: 1930, kind: OccasionKind.memorial),
    ], newYear);

    expect(entries.single.count, isNull);
  });

  test('a birthday without a year has no count', () {
    final entries = upcoming([
      card(['Mum'], month: 3, day: 1),
    ], newYear);

    expect(entries.single.count, isNull);
  });

  test('the count is for the occurrence shown, not for today', () {
    final entries = upcoming([
      card(['Mum'], month: 1, day: 10, year: 1967),
    ], const LocalDate(2026, 12, 20));

    expect(entries.single.count, 60);
  });

  test('D71 29 February shows and sorts as 28 February in 2027', () {
    final entries = upcoming([
      card(['Leap'], month: 2, day: 29),
      card(['Late'], month: 2, day: 28),
    ], newYear);

    expect(entries.first.on, const LocalDate(2027, 2, 28));
    expect(namesIn(entries), ['Late', 'Leap']);
  });
}
