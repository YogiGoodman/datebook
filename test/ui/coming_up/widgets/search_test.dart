import 'package:datebook/ui/card_editor/widgets/card_editor_screen.dart';
import 'package:datebook/ui/coming_up/widgets/search_overlay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/fakes/fake_library.dart';
import '../../circles/circles_harness.dart';

/// Ten cards from 5 January 2027, so the counter shows; none in December.
FakeLibrary tenCards() {
  final library = FakeLibrary();
  const names = [
    'Ann',
    'Ben',
    'Cal',
    'Dee',
    'Eve',
    'Fay',
    'Gus',
    'Priya',
    'Zoë Priest',
    'Hal',
  ];
  for (var i = 0; i < names.length; i++) {
    addCard(library, names[i], month: i + 1, day: i + 5);
  }
  return library;
}

Finder inSearch(Finder finder) =>
    find.descendant(of: find.byType(SearchOverlay), matching: finder);

Future<void> pull(WidgetTester tester, double by) async {
  await tester.timedDrag(
    shownDeck,
    Offset(0, by),
    const Duration(milliseconds: 400),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group(platform.name, () {
      testWidgets('S1.1 a pull down opens search with the keyboard up', (
        tester,
      ) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await pull(tester, 120);
        expect(find.byType(SearchOverlay), findsOneWidget);
        expect(tester.testTextInput.isVisible, isTrue);
      });

      testWidgets('the magnifying glass brings the keyboard up even when '
          'something else has focus', (tester) async {
        await pumpHome(tester, tenCards(), platform: platform);
        Focus.of(tester.element(find.text('Ann').first)).requestFocus();
        await tester.pump();
        expect(FocusManager.instance.primaryFocus, isNotNull);
        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isTrue);
      });

      testWidgets('a short pull does nothing', (tester) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await pull(tester, 40);
        expect(find.byType(SearchOverlay), findsNothing);
      });

      testWidgets(
        'S1.2 pri lists Priya soonest first and a tap moves the stack to her',
        (tester) async {
          await pumpHome(tester, tenCards(), platform: platform);
          await tester.tap(find.byTooltip('Search'));
          await tester.pumpAndSettle();
          await tester.enterText(inSearch(find.byType(EditableText)), 'PRÌ');
          await tester.pumpAndSettle();
          final priya = inSearch(find.text('Priya'));
          final zoe = inSearch(find.text('Zoë Priest'));
          expect(priya, findsOneWidget);
          expect(zoe, findsOneWidget);
          expect(
            tester.getTopLeft(priya).dy,
            lessThan(tester.getTopLeft(zoe).dy),
          );
          expect(inSearch(find.text('Ann')), findsNothing);

          await tester.tap(priya);
          await tester.pumpAndSettle();
          expect(find.byType(SearchOverlay), findsNothing);
          expect(find.text('8 of 10'), findsOneWidget);
        },
      );

      testWidgets('S1.3 no match offers Add a card with the name typed', (
        tester,
      ) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
        await tester.enterText(inSearch(find.byType(EditableText)), 'Mira ');
        await tester.pumpAndSettle();
        expect(inSearch(find.text('No results for “Mira”')), findsOneWidget);

        await tester.tap(inSearch(find.text('Add a card for “Mira”')));
        await tester.pumpAndSettle();
        expect(find.byType(SearchOverlay), findsNothing);
        final editor = find.byType(CardEditorScreen);
        expect(editor, findsOneWidget);
        final fields = tester.widgetList<EditableText>(
          find.descendant(of: editor, matching: find.byType(EditableText)),
        );
        expect(fields.first.controller.text, 'Mira');
      });

      testWidgets('FR-003 the Search button opens search', (tester) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
        expect(find.byType(SearchOverlay), findsOneWidget);
      });

      testWidgets('✕ and back close search and leave the stack', (
        tester,
      ) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
        await tester.tap(
          platform == TargetPlatform.iOS
              ? find.bySemanticsLabel('Close search')
              : find.byTooltip('Close search'),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SearchOverlay), findsNothing);
        expect(find.text('1 of 10'), findsOneWidget);

        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(SearchOverlay), findsNothing);
        expect(find.text('1 of 10'), findsOneWidget);
      });

      testWidgets('Search is only on Coming up', (tester) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await showCircles(tester);
        expect(find.byTooltip('Search'), findsNothing);
      });
    });
  }
}
