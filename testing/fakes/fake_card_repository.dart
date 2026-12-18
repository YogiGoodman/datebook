import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/utils/clock.dart';
import 'package:datebook/utils/result.dart';

import 'fake_library.dart';

final class FakeCardRepository implements CardRepository {
  FakeCardRepository(this._library, this._clock);

  final FakeLibrary _library;
  final Clock _clock;

  @override
  Stream<List<OccasionCard>> watchCards() => _library.watch(_cards);

  @override
  Future<List<OccasionCard>> loadCards() async => _cards();

  @override
  Stream<LibraryCounts> watchCounts() => _library.watch(
    () => (
      people: _library.people.length,
      occasions: _library.occasions.length,
      circles: _library.circles.length,
    ),
  );

  @override
  Future<Result<void>> saveCard(
    Occasion occasion,
    List<Person> people, {
    Set<String> joinCircles = const {},
    Set<String> leaveCircles = const {},
  }) async {
    assert(people.isNotEmpty, 'a card needs at least one person');
    final validation = validateYearlyDate(
      month: occasion.month,
      day: occasion.day,
      year: occasion.year,
      today: LocalDate.fromDateTime(_clock.now()),
    );
    if (validation.reason case final reason?) {
      return Result.err(InvalidOccasion(reason));
    }
    return _write(() {
      for (final circleId in joinCircles) {
        if (!_library.circles.containsKey(circleId)) {
          throw StateError('FOREIGN KEY constraint failed: $circleId');
        }
      }
      for (final person in people) {
        _library.people[person.id] = person;
      }
      _library.occasions[occasion.id] = occasion;
      _library.occasionPeople[occasion.id] = [
        for (final person in people) person.id,
      ];
      for (final circleId in joinCircles) {
        for (final person in people) {
          _library.join(circleId, person.id);
        }
      }
      for (final circleId in leaveCircles) {
        _library.circleMembers[circleId]?.removeWhere(
          (id) => people.any((p) => p.id == id),
        );
      }
    });
  }

  @override
  Future<Result<void>> importCards(
    List<OccasionCard> cards, {
    List<CircleImport> circles = const [],
  }) => _write(() {
    for (final card in cards) {
      for (final person in card.people) {
        _library.people[person.id] = person;
      }
      _library.occasions[card.occasion.id] = card.occasion;
      _library.occasionPeople[card.occasion.id] = [
        for (final person in card.people) person.id,
      ];
    }
    for (final (:circle, :memberIds) in circles) {
      _library.circles[circle.id] = circle;
      for (final personId in memberIds) {
        _library.join(circle.id, personId);
      }
    }
  });

  @override
  Future<Result<void>> savePerson(Person person) =>
      _write(() => _library.people[person.id] = person);

  @override
  Future<Result<String?>> deleteOccasion(String occasionId) async {
    final photo = _library.occasions[occasionId]?.photoPath;
    final done = await _write(() {
      _library.occasions.remove(occasionId);
      _library.occasionPeople.remove(occasionId);
    });
    return switch (done) {
      Ok() => Result.ok(photo),
      Err(:final error, :final stackTrace) => Result.err(error, stackTrace),
    };
  }

  @override
  Future<Result<void>> deletePerson(String personId) =>
      _write(() => _library.deletePerson(personId));

  Future<Result<void>> _write(void Function() write) async {
    try {
      write();
    } on StateError catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
    _library.changed();
    return const Result.ok(null);
  }

  List<OccasionCard> _cards() {
    final occasions = _library.occasions.values.toList()
      ..sort(
        (a, b) => switch (a.month.compareTo(b.month)) {
          0 => switch (a.day.compareTo(b.day)) {
            0 => a.id.compareTo(b.id),
            final byDay => byDay,
          },
          final byMonth => byMonth,
        },
      );
    return [
      for (final occasion in occasions)
        OccasionCard(
          occasion: occasion,
          people: [
            for (final id in _library.occasionPeople[occasion.id]!)
              _library.people[id]!,
          ],
        ),
    ];
  }
}
