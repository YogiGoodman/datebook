import 'package:datebook/data/database/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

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

  test(
    'C3 a person from version 1 keeps everything, with no contact',
    () async {
      final schema = await verifier.schemaAt(1);
      final before = v1.DatabaseAtV1(schema.newConnection());
      await before
          .into(before.people)
          .insert(
            v1.PeopleCompanion.insert(
              id: 'p1',
              name: 'Mum',
              color: 'rose',
              notes: const Value('Loves tulips'),
            ),
          );
      await before.close();

      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 2);
      await db.close();

      final after = v2.DatabaseAtV2(schema.newConnection());
      addTearDown(after.close);
      final person = await after.select(after.people).getSingle();
      expect(person.name, 'Mum');
      expect(person.notes, 'Loves tulips');
      expect(person.contactId, isNull);
    },
  );
}
