import 'package:datebook/data/database/app_database.dart';
import 'package:datebook/data/repositories/circle/circle_repository.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/utils/result.dart';
import 'package:drift/drift.dart';

final class CircleRepositoryDrift implements CircleRepository {
  CircleRepositoryDrift(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Circle>> watchCircles() =>
      (_db.select(_db.circles)
            ..orderBy([(circle) => OrderingTerm.asc(circle.position)]))
          .watch()
          .map((rows) => rows.map(_toCircle).toList(growable: false));

  @override
  Stream<Map<String, List<Circle>>> watchCirclesByPerson() {
    final query = _db.select(_db.circleMembers).join([
      innerJoin(
        _db.circles,
        _db.circles.id.equalsExp(_db.circleMembers.circleId),
      ),
    ])..orderBy([OrderingTerm.asc(_db.circles.position)]);
    return query.watch().map((rows) {
      final byPerson = <String, List<Circle>>{};
      for (final row in rows) {
        byPerson
            .putIfAbsent(row.readTable(_db.circleMembers).personId, () => [])
            .add(_toCircle(row.readTable(_db.circles)));
      }
      return byPerson;
    });
  }

  @override
  Stream<List<String>> watchMemberIds(String circleId) =>
      (_db.select(_db.circleMembers)
            ..where((member) => member.circleId.equals(circleId))
            ..orderBy([(member) => OrderingTerm.asc(member.position)]))
          .watch()
          .map((rows) => [for (final row in rows) row.personId]);

  @override
  Future<Result<void>> createCircle(Circle circle, List<String> memberIds) =>
      Result.guard(
        () => _db.transaction(() async {
          await _db
              .into(_db.circles)
              .insert(
                CirclesCompanion.insert(
                  id: circle.id,
                  name: circle.name,
                  color: circle.color,
                  position: circle.position,
                ),
              );
          await _insertMembers(circle.id, memberIds);
        }),
      );

  @override
  Future<Result<void>> setMembers(String circleId, List<String> personIds) =>
      Result.guard(
        () => _db.transaction(() async {
          await (_db.delete(
            _db.circleMembers,
          )..where((member) => member.circleId.equals(circleId))).go();
          await _insertMembers(circleId, personIds);
        }),
      );

  @override
  Future<Result<void>> addToCircle(String personId, String circleId) =>
      Result.guard(
        () => _db.transaction(() async {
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
        }),
      );

  @override
  Future<Result<void>> removeFromCircle(String personId, String circleId) =>
      Result.guard(
        () =>
            (_db.delete(_db.circleMembers)..where(
                  (m) =>
                      m.circleId.equals(circleId) & m.personId.equals(personId),
                ))
                .go(),
      );

  @override
  Future<Result<void>> updateCircle(
    String circleId, {
    required String name,
    required CardColor color,
    required List<String> personIds,
  }) => Result.guard(
    () => _db.transaction(() async {
      await (_db.update(_db.circles)
            ..where((circle) => circle.id.equals(circleId)))
          .write(CirclesCompanion(name: Value(name), color: Value(color)));
      await (_db.delete(
        _db.circleMembers,
      )..where((member) => member.circleId.equals(circleId))).go();
      await _insertMembers(circleId, personIds);
    }),
  );

  @override
  Future<Result<void>> deleteCircle(String circleId) => Result.guard(
    () => (_db.delete(
      _db.circles,
    )..where((circle) => circle.id.equals(circleId))).go(),
  );

  Future<void> _insertMembers(String circleId, List<String> personIds) =>
      _db.batch(
        (batch) => batch.insertAll(_db.circleMembers, [
          for (final (position, personId) in personIds.indexed)
            CircleMembersCompanion.insert(
              circleId: circleId,
              personId: personId,
              position: position,
            ),
        ], mode: InsertMode.insertOrIgnore),
      );

  static Circle _toCircle(CircleRow row) => Circle(
    id: row.id,
    name: row.name,
    color: row.color,
    position: row.position,
  );
}
