@Tags(['golden'])
library;

import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/page_dots.dart';
import 'package:datebook/ui/core/ui/segmented_switch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/harness.dart';

Widget bar(Widget child) => Center(child: SizedBox(width: 334, child: child));

void main() {
  for (final MapEntry(key: name, value: variant) in goldenVariants.entries) {
    testWidgets('CardActionsRow $name', (tester) async {
      await pumpComponent(
        tester,
        bar(CardActionsRow(onSelected: (_) {}, ink: const Color(0xFF4A2310))),
        size: const Size(390, 120),
        brightness: variant.brightness,
        textScale: variant.textScale,
      );
      await expectLater(
        find.byType(CardActionsRow),
        matchesGoldenFile('controls/card_actions_$name.png'),
      );
    });

    testWidgets('PageDots dots $name', (tester) async {
      await pumpComponent(
        tester,
        bar(const PageDots(count: 5, index: 2)),
        size: const Size(390, 120),
        brightness: variant.brightness,
        textScale: variant.textScale,
      );
      await expectLater(
        find.byType(PageDots),
        matchesGoldenFile('controls/page_dots_$name.png'),
      );
    });

    testWidgets('PageDots counter $name', (tester) async {
      await pumpComponent(
        tester,
        bar(const PageDots(count: 48, index: 2)),
        size: const Size(390, 120),
        brightness: variant.brightness,
        textScale: variant.textScale,
      );
      await expectLater(
        find.byType(PageDots),
        matchesGoldenFile('controls/page_counter_$name.png'),
      );
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('SegmentedSwitch ${platform.name} $name', (tester) async {
        await pumpComponent(
          tester,
          bar(const SegmentedSwitch(selected: HomeSegment.comingUp)),
          size: const Size(390, 120),
          brightness: variant.brightness,
          textScale: variant.textScale,
          platform: platform,
        );
        await expectLater(
          find.byType(SegmentedSwitch),
          matchesGoldenFile('controls/segmented_${platform.name}_$name.png'),
        );
      });
    }
  }
}
