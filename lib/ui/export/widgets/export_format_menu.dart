import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

String exportFormatName(AppLocalizations strings, ExportFormat format) =>
    switch (format) {
      ExportFormat.datebook => strings.exportDatebook,
      ExportFormat.vCard => strings.exportVCard,
      ExportFormat.iCalendar => strings.exportICalendar,
      ExportFormat.csv => strings.exportCsv,
    };

String _line(AppLocalizations strings, ExportFormat format) => switch (format) {
  ExportFormat.datebook => strings.exportDatebookLine,
  ExportFormat.vCard => strings.exportVCardLine,
  ExportFormat.iCalendar => strings.exportICalendarLine,
  ExportFormat.csv => strings.exportCsvLine,
};

/// Export's formats, each with one line on what it's for: an action sheet
/// on iOS, a bottom sheet elsewhere, as Import's sources (journey 8, D86).
Future<void> chooseExportFormat(BuildContext context) async {
  final strings = AppLocalizations.of(context);
  final ExportFormat? format;
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    format = await showCupertinoModalPopup<ExportFormat>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        message: Text(strings.exportFormatsLine),
        actions: [
          for (final value in ExportFormat.values)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(context).pop(value),
              child: Column(
                children: [
                  Text(exportFormatName(strings, value)),
                  Text(
                    _line(strings, value),
                    textAlign: TextAlign.center,
                    style: CupertinoTheme.of(context)
                        .textTheme
                        .tabLabelTextStyle,
                  ),
                ],
              ),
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
    format = await showModalBottomSheet<ExportFormat>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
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
              strings.exportFormatsLine,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final value in ExportFormat.values)
            ListTile(
              title: Text(exportFormatName(strings, value)),
              subtitle: Text(_line(strings, value)),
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
  if (format != null && context.mounted) {
    unawaited(context.push(Routes.export, extra: format));
  }
}
