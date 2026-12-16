import 'dart:async';

import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/contract/read_import_file.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/router.dart';
import 'package:datebook/ui/core/themes/app_theme.dart';
import 'package:datebook/ui/import/widgets/import_source_menu.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DatebookApp extends ConsumerStatefulWidget {
  const DatebookApp({super.key});

  @override
  ConsumerState<DatebookApp> createState() => _DatebookAppState();
}

class _DatebookAppState extends ConsumerState<DatebookApp> {
  late final StreamSubscription<PickedFile> _openedFiles;

  @override
  void initState() {
    super.initState();
    ref.read(remindersProvider);
    _openedFiles = ref.read(openedFileServiceProvider).files.listen(_open);
  }

  @override
  void dispose() {
    unawaited(_openedFiles.cancel());
    super.dispose();
  }

  /// A file from Files, Mail or the share sheet opens in its preview over
  /// the screen that's showing (spec 012 story 2.1).
  Future<void> _open(PickedFile file) async {
    await WidgetsBinding.instance.endOfFrame;
    final context = ref
        .read(routerProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    if (context == null || !context.mounted) return;
    await showFilePreview(context, ref, file);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(platform: defaultTargetPlatform),
      darkTheme: AppTheme.dark(platform: defaultTargetPlatform),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
