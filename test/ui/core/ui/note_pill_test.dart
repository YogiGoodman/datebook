import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/harness.dart';

Future<BuildContext> _pump(WidgetTester tester, TargetPlatform platform) async {
  late BuildContext captured;
  await pumpComponent(
    tester,
    Builder(
      builder: (context) {
        captured = context;
        return const SizedBox.expand();
      },
    ),
    platform: platform,
  );
  return captured;
}

Size _screen(WidgetTester tester) =>
    tester.view.physicalSize / tester.view.devicePixelRatio;

void main() {
  testWidgets('D123 iOS: a frosted capsule at the top with a tick', (
    tester,
  ) async {
    final context = await _pump(tester, TargetPlatform.iOS);
    Note.of(context).show('Card deleted');
    await tester.pumpAndSettle();

    final text = tester.getRect(find.text('Card deleted'));
    expect(text.top, lessThan(_screen(tester).height / 4));
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.checkmark_circle_fill), findsOneWidget);
  });

  testWidgets('D123 iOS: a failure shows the warning symbol', (tester) async {
    final context = await _pump(tester, TargetPlatform.iOS);
    Note.of(context).show("Couldn't save the card. Try again.", failed: true);
    await tester.pumpAndSettle();

    expect(
      find.byIcon(CupertinoIcons.exclamationmark_circle_fill),
      findsOneWidget,
    );
  });

  testWidgets('D123 Android: a snackbar at the bottom, text at the start, '
      'with no symbol', (tester) async {
    final context = await _pump(tester, TargetPlatform.android);
    Note.of(context).show('Card deleted');
    await tester.pumpAndSettle();

    final box = find.ancestor(
      of: find.text('Card deleted'),
      matching: find.byType(DecoratedBox),
    );
    final rect = tester.getRect(box.first);
    final screen = _screen(tester);
    expect(rect.bottom, greaterThan(screen.height / 2));
    expect(rect.width, greaterThan(screen.width * 0.8));
    final text = tester.getRect(find.text('Card deleted'));
    expect(text.left - rect.left, closeTo(AppSpacing.m, 1));
    final decoration =
        tester.widget<DecoratedBox>(box.first).decoration as BoxDecoration;
    expect(decoration.borderRadius, const BorderRadius.all(AppRadii.snackbar));
    expect(find.byType(Icon), findsNothing);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('D123 ${platform.name}: it leaves on its own after about '
        '4 seconds', (tester) async {
      final context = await _pump(tester, platform);
      Note.of(context).show('Card deleted');
      await tester.pumpAndSettle();
      await tester.pump(
        AppMotion.noteShown - const Duration(milliseconds: 100),
      );
      expect(find.text('Card deleted'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Card deleted'), findsNothing);
    });
  }

  testWidgets('D123 a new note replaces the one showing', (tester) async {
    final context = await _pump(tester, TargetPlatform.android);
    Note.of(context).show('Card deleted');
    await tester.pumpAndSettle();
    Note.of(context).show('2 cards added');
    await tester.pumpAndSettle();

    expect(find.text('Card deleted'), findsNothing);
    expect(find.text('2 cards added'), findsOneWidget);
  });

  testWidgets('D123 a screen reader hears it', (tester) async {
    final context = await _pump(tester, TargetPlatform.iOS);
    Note.of(context).show('Card deleted');
    await tester.pumpAndSettle();

    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('Card deleted'),
    );
  });
}
