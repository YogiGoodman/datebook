import 'dart:ui' show CheckedState;

import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/ui/card_editor/widgets/card_editor_screen.dart';
import 'package:datebook/ui/circles/widgets/circle_sheet.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/circle_card.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/page_dots.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../circles_harness.dart';

late FakeLibrary library;

Finder get createButton => find.byType(BarSaveButton);

double createOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.descendant(of: createButton, matching: find.byType(Opacity)),
    )
    .opacity;

Finder tile(String name) => find.descendant(
  of: find.byType(CircleSheet),
  matching: find.bySemanticsLabel(name),
);

bool isChecked(WidgetTester tester, String name) =>
    tester.getSemantics(tile(name)).flagsCollection.isChecked ==
    CheckedState.isTrue;

void main() {
  setUp(() {
    library = FakeLibrary();
    addCard(library, 'Ann', month: 1, day: 5);
    addCard(library, 'Ben', month: 2, day: 9);
    addCard(library, 'Cal', month: 3, day: 1);
    addCard(library, 'Dee', month: 4, day: 2);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group('on ${platform.name}', () {
      testWidgets('S1.2 Family, three ticks and Create in four taps', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);

        await showCircles(tester); // 1
        await tester.tap(find.text('New circle')); // 2
        await tester.pumpAndSettle();
        await tester.tap(find.text('Family')); // 3
        await tester.pump();
        for (final name in ['Ann', 'Ben', 'Cal']) {
          await tester.tap(tile(name));
          await tester.pump();
        }
        expect(isChecked(tester, 'Ann'), isTrue);
        await tester.tap(createButton); // 4
        await tester.pumpAndSettle();

        final circle = library.circles.values.single;
        expect(circle.name, 'Family');
        expect(library.circleMembers[circle.id], ['Ann', 'Ben', 'Cal']);
        expect(find.byType(CircleSheet), findsNothing);
        expect(find.byType(CircleCard).hitTestable(), findsOneWidget);
        expect(labelled('Family, circle of 3 people'), findsOneWidget);
        semantics.dispose();
      });

      testWidgets('D106 a circle takes the colour picked', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);
        await tester.tap(find.text('New circle'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Family'));
        await tester.pump();
        final mint = find.descendant(
          of: find.byType(CircleSheet),
          matching: find.bySemanticsLabel('Mint'),
        );
        await tester.ensureVisible(mint);
        await tester.tap(mint);
        await tester.pump();
        await tester.tap(createButton);
        await tester.pumpAndSettle();

        expect(library.circles.values.single.color, CardColor.mint);
        semantics.dispose();
      });

      testWidgets('S1.3 Create is dimmed without a name', (tester) async {
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);
        await tester.tap(find.text('New circle'));
        await tester.pumpAndSettle();

        expect(createOpacity(tester), AppColors.dimmedAlpha);
        await tester.tap(createButton);
        await tester.pumpAndSettle();
        expect(library.circles, isEmpty);

        await tester.enterText(find.byType(TextField), '  ');
        await tester.pump();
        expect(createOpacity(tester), AppColors.dimmedAlpha);
        await tester.enterText(find.byType(TextField), 'Book club');
        await tester.pump();
        expect(createOpacity(tester), 1);
      });

      testWidgets('a new circle takes the colour fewest circles have', (
        tester,
      ) async {
        library
          ..circles['a'] = aCircle(id: 'a', name: 'A')
          ..circleMembers['a'] = ['Ann'];
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);
        await tester.tap(find.byTooltip('Add a card'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('New circle').hitTestable().last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Work'));
        await tester.pump();
        await tester.tap(createButton);
        await tester.pumpAndSettle();

        final work = library.circles.values.firstWhere((c) => c.name == 'Work');
        expect(work.color, isNot(library.circles['a']!.color));
        expect(work.position, 1);
        // The new circle comes to the front.
        expect(tester.widget<PageDots>(find.byType(PageDots)).index, 1);
      });

      testWidgets('Edit circle: renamed, members changed, Done', (
        tester,
      ) async {
        library
          ..circles['family'] = aCircle(id: 'family')
          ..circleMembers['family'] = ['Ann', 'Ben'];
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);
        await hold(tester, shownDeck);
        await tester.tap(find.text('Edit circle'));
        await tester.pumpAndSettle();

        expect(find.text('Edit circle'), findsOneWidget);
        expect(isChecked(tester, 'Ben'), isTrue);
        expect(isChecked(tester, 'Cal'), isFalse);
        await tester.enterText(find.byType(TextField), 'Cousins');
        await tester.tap(tile('Ben'));
        await tester.tap(tile('Dee'));
        await tester.pump();
        await tester.tap(createButton);
        await tester.pumpAndSettle();

        expect(library.circles['family']!.name, 'Cousins');
        expect(library.circleMembers['family'], ['Ann', 'Dee']);
        semantics.dispose();
      });

      testWidgets('D51 New card in the edit form opens the editor in it', (
        tester,
      ) async {
        library
          ..circles['family'] = aCircle(id: 'family')
          ..circleMembers['family'] = ['Ann'];
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);
        await hold(tester, shownDeck);
        await tester.tap(find.text('Edit circle'));
        await tester.pumpAndSettle();

        await tester.tap(tile('New card'));
        await tester.pumpAndSettle();

        final editor = tester.widget<CardEditorScreen>(
          find.byType(CardEditorScreen),
        );
        expect(editor.target.circleId, 'family');
        expect(find.byType(CircleSheet), findsNothing);
        semantics.dispose();
      });

      testWidgets('the people grid fits names at 200% text', (tester) async {
        library.people['Ann'] = aPerson(
          id: 'Ann',
          name: 'Annabelle Featherstonehaugh',
        );
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);
        await tester.tap(find.text('New circle'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(DateCard), findsWidgets);
      });
    });
  }
}
