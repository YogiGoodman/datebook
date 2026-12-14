import 'package:datebook/data/database/app_database.dart';
import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/data/repositories/card/card_repository_drift.dart';
import 'package:datebook/data/repositories/circle/circle_repository.dart';
import 'package:datebook/data/repositories/circle/circle_repository_drift.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/data/repositories/settings/settings_repository_drift.dart';
import 'package:datebook/utils/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onDevice();
  ref.onDispose(db.close);
  return db;
});

final cardRepositoryProvider = Provider<CardRepository>(
  (ref) => CardRepositoryDrift(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

final circleRepositoryProvider = Provider<CircleRepository>(
  (ref) => CircleRepositoryDrift(ref.watch(appDatabaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryDrift(ref.watch(appDatabaseProvider)),
);
