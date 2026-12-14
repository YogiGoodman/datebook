import 'package:datebook/data/database/app_database.dart';
import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/data/repositories/card/card_repository_drift.dart';
import 'package:datebook/data/repositories/circle/circle_repository.dart';
import 'package:datebook/data/repositories/circle/circle_repository_drift.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/data/repositories/settings/settings_repository_drift.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../../testing/fakes/fake_card_repository.dart';
import '../../../testing/fakes/fake_circle_repository.dart';
import '../../../testing/fakes/fake_library.dart';
import '../../../testing/fakes/fake_settings_repository.dart';
import '../../../testing/fakes/fixed_clock.dart';

typedef Repositories = ({
  CardRepository cards,
  CircleRepository circles,
  SettingsRepository settings,
  Future<void> Function(String key, String value) writeRawSetting,
  Future<void> Function() close,
});

final today = DateTime(2026, 12, 14, 9);

Repositories openDrift([QueryExecutor? executor]) {
  final db = AppDatabase(executor ?? NativeDatabase.memory());
  return (
    cards: CardRepositoryDrift(db, FixedClock(today)),
    circles: CircleRepositoryDrift(db),
    settings: SettingsRepositoryDrift(db),
    writeRawSetting: (key, value) => db
        .into(db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        ),
    close: db.close,
  );
}

Repositories openFake() {
  final library = FakeLibrary();
  return (
    cards: FakeCardRepository(library, FixedClock(today)),
    circles: FakeCircleRepository(library),
    settings: FakeSettingsRepository(library),
    writeRawSetting: (key, value) async => library.settings[key] = value,
    close: () async {},
  );
}

/// Every test of a repository runs against drift and against its fake, so
/// the fakes behave like the real thing (A15).
const implementations = {'drift': openDrift, 'fake': openFake};
