import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/ui/segmented_switch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/harness.dart';

void main() {
  late List<String> calls;

  Future<void> pumpSwitch(WidgetTester tester, TargetPlatform platform) =>
      pumpComponent(
        tester,
        Center(
          child: SegmentedSwitch(
            selected: HomeSegment.comingUp,
            onSelected: (segment) => calls.add(segment.name),
            onReselect: () => calls.add('reselect'),
          ),
        ),
        platform: platform,
      );

  setUp(() => calls = []);

  testWidgets('D59 iOS uses the sliding segmented control', (tester) async {
    await pumpSwitch(tester, TargetPlatform.iOS);

    expect(
      find.byType(CupertinoSlidingSegmentedControl<HomeSegment>),
      findsOneWidget,
    );
  });

  testWidgets('D59 Android uses the segmented button', (tester) async {
    await pumpSwitch(tester, TargetPlatform.android);

    expect(find.byType(SegmentedButton<HomeSegment>), findsOneWidget);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets(
      'D66 tapping Coming up while selected reselects on ${platform.name}',
      (tester) async {
        await pumpSwitch(tester, platform);

        await tester.tap(find.text('Coming up'));
        await tester.pumpAndSettle();

        expect(calls, ['reselect']);
      },
    );

    testWidgets('010 choosing Circles reports it on ${platform.name}', (
      tester,
    ) async {
      await pumpSwitch(tester, platform);

      await tester.tap(find.text('Circles'));
      await tester.pumpAndSettle();

      expect(calls, ['circles']);
    });
  }
}
