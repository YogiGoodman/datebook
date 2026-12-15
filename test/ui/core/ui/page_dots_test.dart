import 'package:datebook/ui/core/ui/page_dots.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/harness.dart';

void main() {
  late List<String> moves;

  Future<void> pumpDots(WidgetTester tester, {int count = 5, int index = 2}) =>
      pumpComponent(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: PageDots(
              count: count,
              index: index,
              onPrevious: () => moves.add('previous'),
              onNext: () => moves.add('next'),
            ),
          ),
        ),
      );

  setUp(() => moves = []);

  testWidgets('S2.4 tapping left of the active dot goes back', (tester) async {
    await pumpDots(tester);

    await tester.tapAt(
      tester.getCenter(find.byType(PageDots)) - const Offset(40, 0),
    );

    expect(moves, ['previous']);
  });

  testWidgets('S2.4 tapping right of the active dot goes forward', (
    tester,
  ) async {
    await pumpDots(tester);

    await tester.tapAt(
      tester.getCenter(find.byType(PageDots)) + const Offset(40, 0),
    );

    expect(moves, ['next']);
  });

  testWidgets('the first card has nothing before it', (tester) async {
    await pumpDots(tester, index: 0);

    await tester.tapAt(
      tester.getTopLeft(find.byType(PageDots)) + const Offset(4, 24),
    );

    expect(moves, isEmpty);
  });

  testWidgets('S2.5 more than seven cards show a counter', (tester) async {
    await pumpDots(tester, count: 48);

    expect(find.text('3 of 48'), findsOneWidget);
  });

  testWidgets('seven cards still show dots', (tester) async {
    await pumpDots(tester, count: 7);

    expect(find.text('3 of 7'), findsNothing);
  });

  testWidgets('D17 the control is 48pt tall', (tester) async {
    await pumpDots(tester);

    expect(tester.getSize(find.byType(PageDots)).height, 48);
  });

  testWidgets('D28 screen readers can move with increase and decrease', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpDots(tester);

    expect(
      tester.getSemantics(find.byType(PageDots)),
      matchesSemantics(
        label: 'Card 3 of 5',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    handle.dispose();
  });
}
