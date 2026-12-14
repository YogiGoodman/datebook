import 'dart:async';

import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';

/// The in-memory tables shared by the fake repositories, with the database's
/// cascades and foreign keys.
final class FakeLibrary {
  final people = <String, Person>{};
  final occasions = <String, Occasion>{};
  final occasionPeople = <String, List<String>>{};
  final circles = <String, Circle>{};
  final circleMembers = <String, List<String>>{};
  final settings = <String, String>{};

  final _changes = StreamController<void>.broadcast(sync: true);

  void changed() => _changes.add(null);

  Stream<T> watch<T>(T Function() read) {
    StreamSubscription<void>? changes;
    late final StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        changes = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () async {
        await changes?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }

  void requirePerson(String personId) {
    if (!people.containsKey(personId)) {
      throw StateError('FOREIGN KEY constraint failed: $personId');
    }
  }

  void deletePerson(String personId) {
    people.remove(personId);
    for (final ids in [...occasionPeople.values, ...circleMembers.values]) {
      ids.remove(personId);
    }
    occasionPeople.removeWhere((occasionId, ids) {
      if (ids.isNotEmpty) return false;
      occasions.remove(occasionId);
      return true;
    });
  }

  void join(String circleId, String personId) {
    requirePerson(personId);
    if (!circles.containsKey(circleId)) {
      throw StateError('FOREIGN KEY constraint failed: $circleId');
    }
    final members = circleMembers.putIfAbsent(circleId, () => []);
    if (!members.contains(personId)) members.add(personId);
  }
}
