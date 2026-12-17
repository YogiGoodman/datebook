import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:datebook/ui/export/view_models/share_card.dart';
import 'package:datebook/ui/export/widgets/card_image.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Share from a card's hold menu or its detail; says briefly if it failed.
Future<void> shareCardFrom(
  BuildContext context,
  WidgetRef ref,
  CardView card,
) async {
  final strings = AppLocalizations.of(context);
  final note = Note.of(context);
  final name = cardImageName(CardWords.of(context).names(card));
  // iPad's share sheet needs somewhere to point; the screen will do.
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize
      ? null
      : box.localToGlobal(Offset.zero) & box.size;
  final shared = switch (await Result.guard(() => cardImage(context, card))) {
    Ok(value: final png) => await shareCardImage(
      ref,
      name,
      png,
      origin: origin,
    ),
    Err(:final error) => Err<void>(error),
  };
  if (shared is Err) note.show(strings.exportFailed, failed: true);
}
