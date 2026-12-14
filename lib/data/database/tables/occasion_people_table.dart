import 'package:datebook/data/database/tables/occasions_table.dart';
import 'package:datebook/data/database/tables/people_table.dart';
import 'package:drift/drift.dart';

@DataClassName('OccasionPersonRow')
@TableIndex(name: 'occasion_people_person_id', columns: {#personId})
class OccasionPeople extends Table {
  TextColumn get occasionId =>
      text().references(Occasions, #id, onDelete: KeyAction.cascade)();
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {occasionId, personId};
}
