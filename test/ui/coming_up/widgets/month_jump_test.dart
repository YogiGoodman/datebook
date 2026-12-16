import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/fake_library.dart';
import '../../circles/circles_harness.dart';
import 'search_test.dart' show tenCards;

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group(platform.name, () {
      testWidgets('S2.1 the counter opens 12 months, empty ones dimmed', (
        tester,
      ) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await tester.tap(find.text('1 of 10'));
        await tester.pumpAndSettle();
        expect(find.text('Jump to a month'), findsOneWidget);
        expect(labelled('January 2027, 1 date'), findsOneWidget);
        expect(labelled('December 2027, No dates'), findsOneWidget);
        expect(find.text('December'), findsOneWidget);

        await tester.tap(find.text('December'));
        await tester.pumpAndSettle();
        expect(find.text('Jump to a month'), findsOneWidget);
      });

      testWidgets('S2.2 a month moves the stack to its first card', (
        tester,
      ) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await tester.tap(find.text('1 of 10'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('August'));
        await tester.pumpAndSettle();
        expect(find.text('Jump to a month'), findsNothing);
        expect(find.text('8 of 10'), findsOneWidget);
      });

      testWidgets('with seven cards the dots keep their tap', (tester) async {
        final library = FakeLibrary();
        for (final (i, name) in ['Ann', 'Ben', 'Cal'].indexed) {
          addCard(library, name, month: i + 2, day: 1);
        }
        await pumpHome(tester, library, platform: platform);
        final dots = labelled('Card 1 of 3');
        await tester.tapAt(tester.getCenter(dots) + const Offset(40, 0));
        await tester.pumpAndSettle();
        expect(find.text('Jump to a month'), findsNothing);
        expect(labelled('Card 2 of 3'), findsOneWidget);
      });
    });
  }
}
