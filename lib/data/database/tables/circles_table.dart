import 'package:datebook/domain/models/card_color.dart';
import 'package:drift/drift.dart';

@DataClassName('CircleRow')
class Circles extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get color => textEnum<CardColor>()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
