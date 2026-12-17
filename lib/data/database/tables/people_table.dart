import 'package:datebook/domain/models/card_color.dart';
import 'package:drift/drift.dart';

@DataClassName('PersonRow')
class People extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get color => textEnum<CardColor>()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get remindDayBefore =>
      boolean().withDefault(const Constant(false))();
  TextColumn get contactId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
