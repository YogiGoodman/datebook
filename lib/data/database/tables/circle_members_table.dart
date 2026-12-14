import 'package:datebook/data/database/tables/circles_table.dart';
import 'package:datebook/data/database/tables/people_table.dart';
import 'package:drift/drift.dart';

@DataClassName('CircleMemberRow')
@TableIndex(name: 'circle_members_person_id', columns: {#personId})
class CircleMembers extends Table {
  TextColumn get circleId =>
      text().references(Circles, #id, onDelete: KeyAction.cascade)();
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {circleId, personId};
}
