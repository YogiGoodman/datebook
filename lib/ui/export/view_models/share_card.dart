import 'dart:ui';

import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/contract/write_export_file.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hands one card to the share sheet as a `.datebook` file, without photos
/// or circles, as Export does by default (spec 006 FR-002).
Future<Result<void>> shareCard(
  WidgetRef ref,
  String occasionId, {
  Rect? origin,
}) => Result.guard(() async {
  final cards = await ref.read(cardsProvider.future);
  final card = cards.firstWhere((card) => card.occasion.id == occasionId);
  final set = ExportSet(
    cards: [card],
    circles: const [],
    photos: const {},
    exportedAt: ref.read(clockProvider).now(),
    today: await ref.read(todayProvider.future),
    appVersion: await ref.read(appVersionProvider.future),
  );
  await ref
      .read(shareServiceProvider)
      .shareFile(
        set.fileName(ExportFormat.datebook),
        writeExportFile(ExportFormat.datebook, set),
        origin: origin,
      );
});
