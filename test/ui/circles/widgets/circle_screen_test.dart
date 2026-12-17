import 'package:datebook/ui/card_detail/widgets/card_detail_screen.dart';
import 'package:datebook/ui/card_editor/widgets/card_editor_screen.dart';
import 'package:datebook/ui/circles/widgets/circle_screen.dart';
import 'package:datebook/ui/circles/widgets/circle_sheet.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/face_folder.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../circles_harness.dart';

late FakeLibrary library;

/// A person's name in the pile.
Finder inPile(String name) =>
    find.descendant(of: find.byType(CircleScreen), matching: find.text(name));

Finder symbol(String label) => find.byWidgetPredicate(
  (widget) => widget is BarSymbolButton && widget.label == label,
);

/// The lid's Edit (D118).
Finder get lidEdit =>
    find.descendant(of: find.byType(Lid), matching: find.byType(BarEditButton));

Future<void> openFamily(WidgetTester tester) async {
  await showCircles(tester);
  await tester.tap(shownDeck);
  await tester.pumpAndSettle();
}

Future<void> backGesture(
  WidgetTester tester,
  String method, [
  Map<String, Object?>? args,
]) => tester.binding.defaultBinaryMessenger.handlePlatformMessage(
  'flutter/backgesture',
  const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
  (_) {},
);

void main() {
  setUp(() {
    library = FakeLibrary();
    addCard(library, 'Ann', month: 1, day: 5);
    addCard(library, 'Ben', month: 2, day: 9);
    addCard(library, 'Cal', month: 3, day: 1);
    addCard(library, 'Dee', month: 4, day: 2);
    library
      ..circles['family'] = aCircle(id: 'family')
      ..circleMembers['family'] = ['Cal', 'Ann', 'Ben'];
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group('on ${platform.name}', () {
      testWidgets('S2.1 the lid and the people as a stack, last open', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);
        await openFamily(tester);

        expect(find.byType(Lid), findsOneWidget);
        expect(find.text('Family'), findsWidgets);
        // Cal is last, so open with his weekday; Ann and Ben show lines.
        final ann = tester.getTopLeft(inPile('Ann')).dy;
        final ben = tester.getTopLeft(inPile('Ben')).dy;
        final cal = tester.getTopLeft(inPile('Cal')).dy;
        expect(ann, lessThan(ben));
        expect(ben, lessThan(cal));
        expect(inPile('Monday'), findsOneWidget);
        expect(inPile('Birthday · Jan 5'), findsOneWidget);
        expect(inPile('Birthday · Feb 9'), findsOneWidget);
        expect(inPile('Birthday · Mar 1'), findsNothing);
        expect(ben - ann, AppSizes.stackPeek);
        expect(labelled('Cal,'), findsOneWidget);
        expect(find.text('Dee'), findsNothing);
        semantics.dispose();
      });

      testWidgets('S2.2 a tap opens a card in place, a second opens it', (
        tester,
      ) async {
        await pumpHome(tester, library, platform: platform);
        await openFamily(tester);

        await tester.tap(inPile('Ben'));
        await tester.pumpAndSettle();
        expect(find.byType(CardDetailScreen), findsNothing);
        expect(inPile('Birthday · Feb 9'), findsNothing);
        expect(inPile('Birthday · Mar 1'), findsOneWidget);

        await tester.tap(inPile('Ben'));
        await tester.pumpAndSettle();
        expect(find.byType(CardDetailScreen), findsOneWidget);
        expect(find.text('Ben'), findsWidgets);

        await tester.tap(find.byType(BarCloseButton));
        await tester.pumpAndSettle();
        expect(find.byType(CardDetailScreen), findsNothing);
        expect(find.byType(CircleScreen), findsOneWidget);
      });

      testWidgets('D110 hold a card, Edit, and Save returns to the pile', (
        tester,
      ) async {
        await pumpHome(tester, library, platform: platform);
        await openFamily(tester);

        await hold(tester, inPile('Ann'));
        await tester.tap(find.text('Edit').last);
        await tester.pumpAndSettle();
        expect(find.byType(CardEditorScreen), findsOneWidget);
        await tester.enterText(find.byType(EditableText).first, 'Annie');
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BarSaveButton));
        await tester.pumpAndSettle();

        expect(find.byType(CardEditorScreen), findsNothing);
        expect(find.byType(CircleScreen), findsOneWidget);
        expect(library.people.values.map((p) => p.name), contains('Annie'));
      });

      testWidgets('S2.3 Back and a tap on the lid gather them', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);
        await openFamily(tester);

        await tester.tap(symbol('Back'));
        await tester.pumpAndSettle();
        expect(find.byType(CircleScreen), findsNothing);

        await tester.tap(shownDeck);
        await tester.pumpAndSettle();
        await tester.tapAt(tester.getCenter(find.byType(Lid)));
        await tester.pumpAndSettle();
        expect(find.byType(CircleScreen), findsNothing);
        semantics.dispose();
      });

      testWidgets('S2.4 an interrupted open reverses from where it is', (
        tester,
      ) async {
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);
        await tester.tap(shownDeck);
        await tester.pump();
        await tester.pump(AppMotion.expandDuration ~/ 3);
        final route = ModalRoute.of(tester.element(find.byType(CircleScreen)))!;
        final partway = route.animation!.value;
        expect(partway, inExclusiveRange(0, 1));

        Navigator.of(tester.element(find.byType(CircleScreen))).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(route.animation!.value, lessThan(partway));
        expect(route.animation!.value, greaterThan(0));
        await tester.pumpAndSettle();
        expect(find.byType(CircleScreen), findsNothing);
      });

      testWidgets('D118 the lid has Back, the name and count, and Edit only', (
        tester,
      ) async {
        await pumpHome(tester, library, platform: platform);
        await openFamily(tester);
        expect(lidEdit, findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(Lid),
            matching: find.byType(FaceFolder),
          ),
          findsNothing,
        );
        expect(symbol('Add people'), findsNothing);
        // As tall as its content, with no room left from the old folder.
        expect(
          tester.getSize(find.byType(Lid)).height,
          tester
                  .getSize(
                    find
                        .descendant(
                          of: find.byType(Lid),
                          matching: find.byType(Row),
                        )
                        .first,
                  )
                  .height +
              2 * AppSpacing.m,
        );
      });

      testWidgets(
        'S3.1 Edit opens the picker with members ticked and New card',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await pumpHome(tester, library, platform: platform);
          await openFamily(tester);

          await tester.tap(lidEdit);
          await tester.pumpAndSettle();

          expect(find.byType(CircleSheet), findsOneWidget);
          expect(find.text('Edit circle'), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(CircleSheet),
              matching: find.bySemanticsLabel('New card'),
            ),
            findsOneWidget,
          );
          semantics.dispose();
        },
      );

      testWidgets('S4.1 New card from inside Family fills Family', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);
        await openFamily(tester);
        await tester.tap(lidEdit);
        await tester.pumpAndSettle();

        await tester.tap(
          find.descendant(
            of: find.byType(CircleSheet),
            matching: find.bySemanticsLabel('New card'),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<CardEditorScreen>(find.byType(CardEditorScreen))
              .target
              .circleId,
          'family',
        );
        semantics.dispose();
      });

      testWidgets('a deleted circle closes its screen', (tester) async {
        await pumpHome(tester, library, platform: platform);
        await openFamily(tester);

        library
          ..circles.remove('family')
          ..circleMembers.remove('family')
          ..changed();
        await tester.pumpAndSettle();

        expect(find.byType(CircleScreen), findsNothing);
      });
    });
  }

  testWidgets('S2.3 the iOS edge swipe gathers them', (tester) async {
    await pumpHome(tester, library);
    await openFamily(tester);

    await tester.dragFrom(const Offset(4, 500), const Offset(300, 0));
    await tester.pumpAndSettle();

    expect(find.byType(CircleScreen), findsNothing);
  });

  testWidgets('S2.3 a short iOS edge swipe stays', (tester) async {
    await pumpHome(tester, library);
    await openFamily(tester);

    final gesture = await tester.startGesture(const Offset(4, 500));
    await gesture.moveBy(const Offset(20, 0));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump(const Duration(seconds: 1));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(CircleScreen), findsOneWidget);
  });

  testWidgets("S2.3 Android's predictive back gathers them", (tester) async {
    await pumpHome(tester, library, platform: TargetPlatform.android);
    await openFamily(tester);
    final route = ModalRoute.of(tester.element(find.byType(CircleScreen)))!;

    await backGesture(tester, 'startBackGesture', {
      'touchOffset': [5.0, 300.0],
      'progress': 0.0,
      'swipeEdge': 0,
    });
    await backGesture(tester, 'updateBackGestureProgress', {
      'x': 100.0,
      'y': 300.0,
      'progress': 0.4,
      'swipeEdge': 0,
    });
    await tester.pump();
    // The preview follows the finger.
    expect(route.animation!.value, closeTo(0.6, 0.01));
    await backGesture(tester, 'commitBackGesture');
    await tester.pumpAndSettle();

    expect(find.byType(CircleScreen), findsNothing);
  });

  testWidgets('S2.3 Android back gathers them', (tester) async {
    await pumpHome(tester, library, platform: TargetPlatform.android);
    await openFamily(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(CircleScreen), findsNothing);
    expect(find.text('Circles'), findsOneWidget);
  });

  testWidgets('D43 Reduce Motion cross-fades in 150ms with no flight', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpHome(tester, library);
    await showCircles(tester);

    await tester.tap(shownDeck);
    await tester.pump();
    await tester.pump(AppMotion.circleFade ~/ 2);
    final route = ModalRoute.of(tester.element(find.byType(CircleScreen)))!;
    expect(route.animation!.value, inExclusiveRange(0, 1));
    expect(
      tester.widget<HeroMode>(find.byType(HeroMode).last).enabled,
      isFalse,
    );
    await tester.pump(AppMotion.circleFade ~/ 2);
    expect(route.animation!.value, 1);
  });
}
