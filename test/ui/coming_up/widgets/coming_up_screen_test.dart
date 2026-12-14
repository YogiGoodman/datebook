import 'package:datebook/ui/core/datebook_app.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/fakes/fake_app.dart';

Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(overrides: fakeAppOverrides(), child: const DatebookApp()),
  );
  await tester.pumpAndSettle();
}

Color pageColor(WidgetTester tester) =>
    tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor ??
    Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor;

void main() {
  testWidgets('shows the localised title and placeholder', (tester) async {
    await pumpApp(tester);

    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Your dates will appear here.'), findsOneWidget);
  });

  testWidgets('uses the light page by default', (tester) async {
    await pumpApp(tester);

    expect(pageColor(tester), AppColors.pageLight);
  });

  testWidgets('uses the dark theme when the platform is dark', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpApp(tester);

    expect(pageColor(tester), AppColors.pageDark);
  });

  testWidgets('has no overflow at 200% text on a 320 × 568 window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Coming up'), findsOneWidget);
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  testWidgets('marks the title as a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);

    expect(
      tester.getSemantics(find.text('Coming up')),
      matchesSemantics(label: 'Coming up', isHeader: true),
    );
    semantics.dispose();
  });
}
