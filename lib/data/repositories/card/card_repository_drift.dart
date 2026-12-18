import 'package:datebook/data/database/app_database.dart';
import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/utils/clock.dart';
import 'package:datebook/utils/result.dart';
import 'package:drift/drift.dart';

final class CardRepositoryDrift implements CardRepository {
  CardRepositoryDrift(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Stream<List<OccasionCard>> watchCards() => _cardsQuery().watch().map(_group);

  @override
  Future<List<OccasionCard>> loadCards() async =>
      _group(await _cardsQuery().get());

  @override
  Stream<LibraryCounts> watchCounts() => _db
      .customSelect(
        'SELECT (SELECT COUNT(*) FROM people) AS people, '
        '(SELECT COUNT(*) FROM occasions) AS occasions, '
        '(SELECT COUNT(*) FROM circles) AS circles',
        readsFrom: {_db.people, _db.occasions, _db.circles},
      )
      .watchSingle()
      .map(
        (row) => (
          people: row.read<int>('people'),
          occasions: row.read<int>('occasions'),
          circles: row.read<int>('circles'),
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
    return Result.guard(
      () => _db.transaction(() async {
        await _writeOccasion(occasion, people);
        for (final circleId in joinCircles) {
          for (final person in people) {
            await _joinCircle(circleId, person.id);
          }
        }
        if (leaveCircles.isNotEmpty) {
          await (_db.delete(_db.circleMembers)..where(
                (member) =>
                    member.circleId.isIn(leaveCircles) &
                    member.personId.isIn([for (final p in people) p.id]),
              ))
              .go();
        }
      }),
    );
  }

  @override
  Future<Result<void>> importCards(
    List<OccasionCard> cards, {
    List<CircleImport> circles = const [],
  }) => Result.guard(
    () => _db.transaction(() async {
      for (final card in cards) {
        await _writeOccasion(card.occasion, card.people);
      }
      for (final (:circle, :memberIds) in circles) {
        await _db
            .into(_db.circles)
            .insertOnConflictUpdate(
              CirclesCompanion.insert(
                id: circle.id,
                name: circle.name,
                color: circle.color,
                position: circle.position,
              ),
            );
        for (final personId in memberIds) {
          await _joinCircle(circle.id, personId);
        }
      }
    }),
  );

  @override
  Future<Result<void>> savePerson(Person person) =>
      Result.guard(() => _upsertPerson(person));

  @override
  Future<Result<String?>> deleteOccasion(String occasionId) => Result.guard(
    () => _db.transaction(() async {
      final query = _db.select(_db.occasions)
        ..where((occasion) => occasion.id.equals(occasionId));
      final photo = (await query.getSingleOrNull())?.photoPath;
      await (_db.delete(
        _db.occasions,
      )..where((occasion) => occasion.id.equals(occasionId))).go();
      return photo;
    }),
  );

  @override
  Future<Result<void>> deletePerson(String personId) => Result.guard(
    () => _db.transaction(() async {
      await (_db.delete(
        _db.people,
      )..where((person) => person.id.equals(personId))).go();
      await _db.customStatement(
        'DELETE FROM occasions '
        'WHERE id NOT IN (SELECT occasion_id FROM occasion_people)',
      );
      _db.notifyUpdates({
        TableUpdate.onTable(_db.occasions, kind: UpdateKind.delete),
        TableUpdate.onTable(_db.occasionPeople, kind: UpdateKind.delete),
      });
    }),
  );

  Future<void> _writeOccasion(Occasion occasion, List<Person> people) async {
    for (final person in people) {
      await _upsertPerson(person);
    }
    await _db
        .into(_db.occasions)
        .insertOnConflictUpdate(
          OccasionsCompanion.insert(
            id: occasion.id,
            kind: occasion.kind,
            month: occasion.month,
            day: occasion.day,
            year: Value(occasion.year),
            label: Value(occasion.label),
            photoPath: Value(occasion.photoPath),
          ),
        );
    await (_db.delete(
      _db.occasionPeople,
    )..where((link) => link.occasionId.equals(occasion.id))).go();
    for (final (position, person) in people.indexed) {
      await _db
          .into(_db.occasionPeople)
          .insert(
            OccasionPeopleCompanion.insert(
              occasionId: occasion.id,
              personId: person.id,
              position: position,
            ),
          );
    }
  }

  Future<void> _upsertPerson(Person person) => _db
      .into(_db.people)
      .insertOnConflictUpdate(
        PeopleCompanion.insert(
          id: person.id,
          name: person.name,
          color: person.color,
          photoPath: Value(person.photoPath),
          notes: Value(person.notes),
          remindDayBefore: Value(person.remindDayBefore),
          contactId: Value(person.contactId),
        ),
      );

  Future<void> _joinCircle(String circleId, String personId) async {
    final count = _db.circleMembers.personId.count();
    final members =
        await (_db.selectOnly(_db.circleMembers)
              ..addColumns([count])
              ..where(_db.circleMembers.circleId.equals(circleId)))
            .map((row) => row.read(count)!)
            .getSingle();
    await _db
        .into(_db.circleMembers)
        .insert(
          CircleMembersCompanion.insert(
            circleId: circleId,
            personId: personId,
            position: members,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  JoinedSelectStatement<HasResultSet, dynamic> _cardsQuery() =>
      _db.select(_db.occasions).join([
        innerJoin(
          _db.occasionPeople,
          _db.occasionPeople.occasionId.equalsExp(_db.occasions.id),
        ),
        innerJoin(
          _db.people,
          _db.people.id.equalsExp(_db.occasionPeople.personId),
        ),
      ])..orderBy([
        OrderingTerm.asc(_db.occasions.month),
        OrderingTerm.asc(_db.occasions.day),
        OrderingTerm.asc(_db.occasions.id),
        OrderingTerm.asc(_db.occasionPeople.position),
      ]);

  List<OccasionCard> _group(List<TypedResult> rows) {
    final cards = <String, OccasionCard>{};
    for (final row in rows) {
      final occasion = row.readTable(_db.occasions);
      final person = _toPerson(row.readTable(_db.people));
      cards.update(
        occasion.id,
        (card) => card.copyWith(people: [...card.people, person]),
        ifAbsent: () =>
            OccasionCard(occasion: _toOccasion(occasion), people: [person]),
      );
    }
    return cards.values.toList(growable: false);
  }

  static Person _toPerson(PersonRow row) => Person(
    id: row.id,
    name: row.name,
    color: row.color,
    photoPath: row.photoPath,
    notes: row.notes,
    remindDayBefore: row.remindDayBefore,
    contactId: row.contactId,
  );

  static Occasion _toOccasion(OccasionRow row) => Occasion(
    id: row.id,
    kind: row.kind,
    month: row.month,
    day: row.day,
    year: row.year,
    label: row.label,
    photoPath: row.photoPath,
  );
}
