import 'package:datebook/data/repositories/circle/circle_repository.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/utils/result.dart';

import 'fake_library.dart';

final class FakeCircleRepository implements CircleRepository {
  FakeCircleRepository(this._library);

  final FakeLibrary _library;

  @override
  Stream<List<Circle>> watchCircles() => _library.watch(_circles);

  @override
  Stream<Map<String, List<Circle>>> watchCirclesByPerson() =>
      _library.watch(() {
        final byPerson = <String, List<Circle>>{};
        for (final circle in _circles()) {
          for (final personId
              in _library.circleMembers[circle.id] ?? const <String>[]) {
            byPerson.putIfAbsent(personId, () => []).add(circle);
          }
        }
        return byPerson;
      });

  @override
  Stream<List<String>> watchMemberIds(String circleId) =>
      _library.watch(() => [...?_library.circleMembers[circleId]]);

  @override
  Future<Result<void>> createCircle(Circle circle, List<String> memberIds) =>
      _write(() {
        if (_library.circles.containsKey(circle.id)) {
          throw StateError('UNIQUE constraint failed: ${circle.id}');
        }
        memberIds.forEach(_library.requirePerson);
        _library.circles[circle.id] = circle;
        for (final id in memberIds) {
          _library.join(circle.id, id);
        }
      });

  @override
  Future<Result<void>> setMembers(String circleId, List<String> personIds) =>
      _write(() {
        personIds.forEach(_library.requirePerson);
        _library.circleMembers[circleId] = [];
        for (final id in personIds) {
          _library.join(circleId, id);
        }
      });

  @override
  Future<Result<void>> addToCircle(String personId, String circleId) =>
      _write(() => _library.join(circleId, personId));

  @override
  Future<Result<void>> removeFromCircle(String personId, String circleId) =>
      _write(() => _library.circleMembers[circleId]?.remove(personId));

  @override
  Future<Result<void>> updateCircle(
    String circleId, {
    required String name,
    required CardColor color,
    required List<String> personIds,
  }) => _write(() {
    personIds.forEach(_library.requirePerson);
    final circle = _library.circles[circleId];
    if (circle != null) {
      _library.circles[circleId] = circle.copyWith(name: name, color: color);
    }
    _library.circleMembers[circleId] = [];
    for (final id in personIds) {
      _library.join(circleId, id);
    }
  });

  @override
  Future<Result<void>> deleteCircle(String circleId) => _write(() {
    _library.circles.remove(circleId);
    _library.circleMembers.remove(circleId);
  });

  Future<Result<void>> _write(void Function() write) async {
    try {
      write();
    } on StateError catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
    _library.changed();
    return const Result.ok(null);
  }

  List<Circle> _circles() =>
      _library.circles.values.toList()
        ..sort((a, b) => a.position.compareTo(b.position));
}
