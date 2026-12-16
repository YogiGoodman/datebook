import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/contract/read_import_file.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/import/view_models/import_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Import's sources: an action sheet on iOS, a bottom sheet elsewhere (spec
/// 012, D86). Contacts and Calendar join with their pull requests.
Future<void> chooseImportSource(BuildContext context, WidgetRef ref) async {
  final strings = AppLocalizations.of(context);
  final sources = [
    (ImportSource.file, strings.importFromFile, Icons.description_outlined),
  ];
  final ImportSource? source;
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    source = await showCupertinoModalPopup<ImportSource>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        message: Text(strings.importSourcesLine),
        actions: [
          for (final (value, label, _) in sources)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(context).pop(value),
              child: Text(label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancelButton),
        ),
      ),
    );
  } else {
    source = await showModalBottomSheet<ImportSource>(
      context: context,
      useSafeArea: true,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.s,
            ),
            child: Text(
              strings.importSourcesLine,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final (value, label, icon) in sources)
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.of(context).pop(value),
            ),
          ListTile(
            title: Text(strings.cancelButton),
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
  if (source == ImportSource.file && context.mounted) {
    await importFile(context, ref);
  }
}

/// Picks a file and opens its preview (story 2.1).
Future<void> importFile(BuildContext context, WidgetRef ref) async {
  final picked = await ref.read(filePickServiceProvider).pick();
  if (picked == null || !context.mounted) return;
  await showFilePreview(context, ref, picked);
}

/// Reads [file] and opens its preview over the screen that's showing.
Future<void> showFilePreview(
  BuildContext context,
  WidgetRef ref,
  PickedFile file,
) async {
  final dayFirst = CardWords.of(context).dayFirst;
  final today = await ref.read(todayProvider.future);
  if (!context.mounted) return;
  final preview = readImportFile(
    file.name,
    file.bytes,
    today: today,
    dayFirst: dayFirst,
  );
  unawaited(
    context.push(
      Routes.importPreview,
      extra: (source: ImportSource.file, preview: preview),
    ),
  );
}
