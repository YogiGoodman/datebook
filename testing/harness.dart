import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps [child] in a themed, localised app at [size], for component tests
/// and goldens.
Future<void> pumpComponent(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 640),
  Brightness brightness = Brightness.light,
  double textScale = 1,
  TargetPlatform platform = TargetPlatform.android,
  bool highContrast = false,
  bool disableAnimations = false,
  bool settle = true,
}) async {
  await initializeDateFormatting();
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..localesTestValue = const [Locale('en', 'GB')]
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      highContrast: highContrast,
      disableAnimations: disableAnimations,
    );
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final theme = brightness == Brightness.dark
      ? AppTheme.dark(platform: platform)
      : AppTheme.light(platform: platform);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme.copyWith(platform: platform),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// Light, dark and 200% text, the three variants every shared component has
/// a golden for (SC-002).
const goldenVariants = <String, ({Brightness brightness, double textScale})>{
  'light': (brightness: Brightness.light, textScale: 1),
  'dark': (brightness: Brightness.dark, textScale: 1),
  'text200': (brightness: Brightness.light, textScale: 2),
};
