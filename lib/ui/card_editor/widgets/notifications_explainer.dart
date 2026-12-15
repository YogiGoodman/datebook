import 'dart:async';

import 'package:datebook/config/dependencies.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// After a card is saved, explains the monthly note once, then Turn on
/// shows the system prompt (spec 007 story 4).
Future<void> explainNotificationsIfDue(
  BuildContext context,
  WidgetRef ref,
) async {
  final explain = ref.read(explainNotificationsProvider);
  if (!await explain.isDue() || !context.mounted) return;
  final turnOn = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => const _Explainer(),
  );
  await explain.answer(turnOn: turnOn ?? false);
}

class _Explainer extends StatelessWidget {
  const _Explainer();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              strings.explainTitle,
              style: AppText.of(context).cardName,
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(strings.explainBody),
          const SizedBox(height: AppSpacing.l),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.explainTurnOn),
          ),
          const SizedBox(height: AppSpacing.s),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.explainNotNow),
          ),
        ],
      ),
    );
  }
}
