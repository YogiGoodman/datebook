import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/harness.dart';

Future<BuildContext> _pump(WidgetTester tester) async {
  late BuildContext captured;
  await pumpComponent(
    tester,
    Builder(
      builder: (context) {
        captured = context;
        return const SizedBox.expand();
      },
    ),
  );
  return captured;
}

void main() {
  testWidgets('D123 a note is a small pill, centred near the bottom', (
    tester,
  ) async {
    final context = await _pump(tester);
    Note.of(context).show('Card deleted');
    await tester.pumpAndSettle();

    final pill = tester.getRect(
      find.ancestor(
        of: find.text('Card deleted'),
        matching: find.byType(DecoratedBox),
      ),
    );
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(pill.width, lessThan(screen.width * 0.6));
    expect(pill.center.dx, closeTo(screen.width / 2, 1));
    expect(pill.bottom, greaterThan(screen.height / 2));
    final shape =
        tester
                .widget<DecoratedBox>(
                  find.ancestor(
                    of: find.text('Card deleted'),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as ShapeDecoration;
    expect(shape.shape, isA<StadiumBorder>());
  });

  testWidgets('D123 it leaves on its own after about 4 seconds', (
    tester,
  ) async {
    final context = await _pump(tester);
    Note.of(context).show('Card deleted');
    await tester.pumpAndSettle();
    await tester.pump(AppMotion.noteShown - const Duration(milliseconds: 100));
    expect(find.text('Card deleted'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Card deleted'), findsNothing);
  });

  testWidgets('D123 a new note replaces the one showing', (tester) async {
    final context = await _pump(tester);
    Note.of(context).show('Card deleted');
    await tester.pumpAndSettle();
    Note.of(context).show('2 cards added');
    await tester.pumpAndSettle();

    expect(find.text('Card deleted'), findsNothing);
    expect(find.text('2 cards added'), findsOneWidget);
  });

  testWidgets('D123 a screen reader hears it', (tester) async {
    final context = await _pump(tester);
    Note.of(context).show('Card deleted');
    await tester.pumpAndSettle();

    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('Card deleted'),
    );
  });
}
