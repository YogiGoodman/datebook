import 'package:datebook/ui/core/ui/deck/deck.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<PageController> pumpPages(
  WidgetTester tester, {
  bool reduceMotion = false,
}) async {
  final controller = PageController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: PageView.builder(
          controller: controller,
          itemCount: 60,
          itemBuilder: (_, i) => Text('$i'),
        ),
      ),
    ),
  );
  return controller;
}

void main() {
  testWidgets('a long move springs only the last eight cards', (tester) async {
    final controller = await pumpPages(tester);
    moveDeck(
      tester.element(find.byType(PageView)),
      controller,
      40,
      lastIndex: 59,
    );
    await tester.pump();
    expect(controller.page, greaterThanOrEqualTo(32));
    await tester.pumpAndSettle();
    expect(controller.page, 40);
  });

  testWidgets('Reduce Motion jumps', (tester) async {
    final controller = await pumpPages(tester, reduceMotion: true);
    moveDeck(
      tester.element(find.byType(PageView)),
      controller,
      40,
      lastIndex: 59,
    );
    await tester.pump();
    expect(controller.page, 40);
  });
}
