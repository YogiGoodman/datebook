import 'package:datebook/data/database/app_database.steps.dart';
import 'package:datebook/data/database/tables/circle_members_table.dart';
import 'package:datebook/data/database/tables/circles_table.dart';
import 'package:datebook/data/database/tables/occasion_people_table.dart';
import 'package:datebook/data/database/tables/occasions_table.dart';
import 'package:datebook/data/database/tables/people_table.dart';
import 'package:datebook/data/database/tables/settings_table.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [People, Occasions, OccasionPeople, Circles, CircleMembers, Settings],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Application Support on iOS and the files directory on Android, both
  /// included in OS backup (D69).
  factory AppDatabase.onDevice() => AppDatabase(
    driftDatabase(
      name: 'datebook',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    ),
  );

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // A contact link for Call and Message (spec 012 FR-005).
      from1To2: (m, schema) =>
          m.addColumn(schema.people, schema.people.contactId),
      // An anniversary's photo (spec 018 FR-004).
      from2To3: (m, schema) =>
          m.addColumn(schema.occasions, schema.occasions.photoPath),
    ),
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
