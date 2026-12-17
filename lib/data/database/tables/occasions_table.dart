import 'package:datebook/domain/models/occasion.dart';
import 'package:drift/drift.dart';

@DataClassName('OccasionRow')
class Occasions extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<OccasionKind>()();
  IntColumn get month => integer()();
  IntColumn get day => integer()();
  IntColumn get year => integer().nullable()();
  TextColumn get label => text().nullable()();

  /// An anniversary's own photo, by file name (spec 018).
  TextColumn get photoPath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('birthday', 'anniversary', 'memorial', 'other'))",
    'CHECK (month BETWEEN 1 AND 12)',
    'CHECK (day BETWEEN 1 AND CASE WHEN month = 2 THEN 29 '
        'WHEN month IN (4, 6, 9, 11) THEN 30 ELSE 31 END)',
  ];
}
