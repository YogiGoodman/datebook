import 'package:datebook/data/database/app_database.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('FR-009 the tables match the newest snapshot', () async {
    final db = AppDatabase(
      await verifier.startAt(GeneratedHelper.versions.last),
    );
    addTearDown(db.close);

    await db.validateDatabaseSchema();
  });

  const versions = GeneratedHelper.versions;
  for (final (i, from) in versions.indexed) {
    for (final to in versions.skip(i + 1)) {
      test('migrates from schema $from to $to', () async {
        final db = AppDatabase((await verifier.schemaAt(from)).newConnection());
        await verifier.migrateAndValidate(db, to);
        await db.close();
      });
    }
  }
}
