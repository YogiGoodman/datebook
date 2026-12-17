import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:datebook/ui/export/view_models/share_card.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Share from a card's hold menu or its detail; says briefly if it failed.
Future<void> shareCardFrom(
  BuildContext context,
  WidgetRef ref,
  String occasionId,
) async {
  final strings = AppLocalizations.of(context);
  final note = Note.of(context);
  // iPad's share sheet needs somewhere to point; the screen will do.
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize
      ? null
      : box.localToGlobal(Offset.zero) & box.size;
  if (await shareCard(ref, occasionId, origin: origin) is Err) {
    note.show(strings.exportFailed, failed: true);
  }
}
