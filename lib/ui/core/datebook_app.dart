import 'package:datebook/config/dependencies.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/router.dart';
import 'package:datebook/ui/core/themes/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DatebookApp extends ConsumerStatefulWidget {
  const DatebookApp({super.key});

  @override
  ConsumerState<DatebookApp> createState() => _DatebookAppState();
}

class _DatebookAppState extends ConsumerState<DatebookApp> {
  @override
  void initState() {
    super.initState();
    ref.read(remindersProvider);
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
