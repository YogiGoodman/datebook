import 'dart:async';

import 'package:datebook/config/dependencies.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/card_editor/widgets/editor_fields.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// After a card is saved, explains the monthly note once and offers the
/// day-before nudge, on to start with; Turn on shows the system prompt
/// (spec 007 story 4, C11, A34).
Future<void> explainNotificationsIfDue(
  BuildContext context,
  WidgetRef ref,
) async {
  final explain = ref.read(explainNotificationsProvider);
  if (!await explain.isDue() || !context.mounted) return;
  final choice = await showModalBottomSheet<({bool turnOn, bool dayBefore})>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => const _Explainer(),
  );
  // Swiped away: the nudge stays as offered, on.
  await explain.answer(
    turnOn: choice?.turnOn ?? false,
    dayBefore: choice?.dayBefore ?? true,
  );
}

class _Explainer extends StatefulWidget {
  const _Explainer();

  @override
  State<_Explainer> createState() => _ExplainerState();
}

class _ExplainerState extends State<_Explainer> {
  var _dayBefore = true;

  void _close({required bool turnOn}) =>
      Navigator.of(context).pop((turnOn: turnOn, dayBefore: _dayBefore));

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
          const SizedBox(height: AppSpacing.m),
          SwitchRow(
            icon: EditorIcons.remind,
            title: strings.explainDayBefore,
            value: _dayBefore,
            onChanged: (on) => setState(() => _dayBefore = on),
          ),
          const SizedBox(height: AppSpacing.l),
          FilledButton(
            onPressed: () => _close(turnOn: true),
            child: Text(strings.explainTurnOn),
          ),
          const SizedBox(height: AppSpacing.s),
          TextButton(
            onPressed: () => _close(turnOn: false),
            child: Text(strings.explainNotNow),
          ),
        ],
      ),
    );
  }
}
