import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/all_dates/widgets/all_dates_view.dart';
import 'package:datebook/ui/card_detail/widgets/card_detail_screen.dart';
import 'package:datebook/ui/coming_up/widgets/card_stack.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/builders/builders.dart';
import '../../../testing/fakes/fake_library.dart';
import '../circles/circles_harness.dart';
import '../coming_up/widgets/search_test.dart' show inSearch, tenCards;

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byTooltip('All dates'));
  await tester.pumpAndSettle();
}

/// Text in All dates, not in the stack it hides or the bar.
Finder inView(String text) =>
    find.descendant(of: find.byType(AllDatesView), matching: find.text(text));

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group(platform.name, () {
      testWidgets('D121 the toggle shows every date in place', (tester) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await _open(tester);
        expect(find.byType(AllDatesView), findsOneWidget);
        expect(find.text('Coming up'), findsOneWidget);
        expect(find.byTooltip('Cards'), findsOneWidget);
        expect(find.text('10 dates'), findsOneWidget);
        expect(inView('January'), findsOne);
        expect(inView('February'), findsOne);
        expect(inView('1 date'), findsWidgets);
      });

      testWidgets('S1.3 a month stacks its cards; the soonest shows its date', (
        tester,
      ) async {
        final library = FakeLibrary();
        addCard(library, 'Ann', month: 1, day: 5);
        addCard(library, 'Ben', month: 1, day: 9);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        expect(inView('2 dates'), findsOneWidget);
        expect(inView('Ann'), findsOneWidget);
        expect(inView('Birthday · Jan 5'), findsOneWidget);
        expect(inView('In 4 days'), findsOneWidget);
        // Ben is last, so nothing covers him: his card is whole.
        expect(inView('Birthday · Jan 9'), findsNothing);
        expect(inView('JAN'), findsWidgets);
        expect(inView('Saturday'), findsWidgets);
        expect(
          tester.getTopLeft(inView('Ben')).dy,
          greaterThan(tester.getTopLeft(inView('Ann')).dy),
        );
      });

      testWidgets('S1.4 today says Today, tomorrow Tomorrow', (tester) async {
        final library = FakeLibrary();
        addCard(library, 'Ann', month: 1, day: 1);
        addCard(library, 'Ben', month: 1, day: 2);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        expect(inView('Today'), findsOneWidget);
        expect(inView('Tomorrow'), findsOneWidget);
      });

      testWidgets('29 February shows on the 28th in a common year', (
        tester,
      ) async {
        final library = FakeLibrary();
        addCard(library, 'Leap', month: 2, day: 29);
        addCard(library, 'Zed', month: 2, day: 28);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        expect(inView('Birthday · Feb 28'), findsOneWidget);
      });

      testWidgets('a couple shows both names', (tester) async {
        final library = FakeLibrary()
          ..people['Sam'] = aPerson(id: 'Sam', name: 'Sam')
          ..people['Leah'] = aPerson(id: 'Leah', name: 'Leah')
          ..occasions['wedding'] = anOccasion(
            id: 'wedding',
            kind: OccasionKind.anniversary,
            month: 3,
            day: 4,
            year: null,
          )
          ..occasionPeople['wedding'] = ['Sam', 'Leah'];
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        expect(inView('Sam & Leah'), findsOneWidget);
        expect(inView('SL'), findsWidgets);
      });

      testWidgets('no cards, no calendar button', (tester) async {
        await pumpHome(tester, FakeLibrary(), platform: platform);
        expect(find.byTooltip('All dates'), findsNothing);
      });

      testWidgets('FR-005 a row reads as one sentence; months are headers', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final library = FakeLibrary();
        addCard(library, 'Ann', month: 1, day: 5);
        addCard(library, 'Ben', month: 1, day: 9);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        final row = find.descendant(
          of: find.byType(AllDatesView),
          matching: labelled('Ann, Birthday, '),
        );
        expect(row, findsOneWidget);
        expect(
          tester.getSemantics(row),
          isSemantics(isButton: true, hasTapAction: true, isExpanded: false),
        );
        expect(
          tester.getSemantics(
            find.descendant(
              of: find.byType(AllDatesView),
              matching: labelled('Ben, Birthday, '),
            ),
          ),
          isSemantics(isButton: false, hasTapAction: false, isExpanded: true),
        );
        expect(
          tester.getSemantics(inView('January')),
          isSemantics(isHeader: true),
        );
        semantics.dispose();
      });

      testWidgets('D119 one card per month is open; a tap swaps it in place', (
        tester,
      ) async {
        final library = FakeLibrary();
        addCard(library, 'Ann', month: 1, day: 5);
        addCard(library, 'Ben', month: 1, day: 9);
        addCard(library, 'Cal', month: 1, day: 12);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        // Cal, the last, is open; Ann and Ben show their lines.
        expect(inView('Birthday · Jan 5'), findsOneWidget);
        expect(inView('Birthday · Jan 12'), findsNothing);

        await tester.tap(inView('Ann'));
        await tester.pumpAndSettle();
        expect(inView('Birthday · Jan 5'), findsNothing);
        expect(inView('Birthday · Jan 12'), findsOneWidget);
        final benTop = tester.getTopLeft(inView('Ben')).dy;
        final calTop = tester.getTopLeft(inView('Cal')).dy;

        await tester.tap(inView('Ben'));
        await tester.pumpAndSettle();
        // Ben opens and Ann folds, so only one card is whole.
        expect(find.byType(CardDetailScreen), findsNothing);
        expect(inView('Birthday · Jan 9'), findsNothing);
        expect(inView('Saturday'), findsOneWidget);
        expect(inView('Birthday · Jan 5'), findsOneWidget);
        expect(inView('Tuesday'), findsNothing);
        // Ann folding lifts Ben, and Ben's whole card pushes Cal down.
        final ben = tester.getTopLeft(inView('Ben')).dy;
        expect(ben, lessThan(benTop));
        expect(
          tester.getTopLeft(inView('Cal')).dy - ben,
          greaterThan(calTop - benTop),
        );

        // Tapping the open card leaves it open.
        await tester.tap(inView('Ben'));
        await tester.pumpAndSettle();
        expect(inView('Saturday'), findsOneWidget);

        await tester.tap(inView('Cal'));
        await tester.pumpAndSettle();
        expect(inView('Birthday · Jan 9'), findsOneWidget);
        expect(inView('Birthday · Jan 12'), findsNothing);
      });

      testWidgets('D119 the open card meets the next with no gap', (
        tester,
      ) async {
        final library = FakeLibrary();
        addCard(library, 'Ann', month: 1, day: 5);
        addCard(library, 'Ben', month: 1, day: 9);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        await tester.tap(inView('Ann'));
        await tester.pumpAndSettle();
        // Ben's card meets Ann's with no gap, and leaves her date tile whole.
        final tileBottom = tester.getBottomLeft(inView('5')).dy;
        final benCardTop =
            tester.getTopLeft(inView('Ben')).dy - AppSpacing.s - AppSpacing.xs;
        expect(benCardTop, greaterThan(tileBottom));
        expect(benCardTop - tileBottom, lessThan(AppSpacing.l));
      });

      testWidgets('D121 a search result goes back to the cards, at it', (
        tester,
      ) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await _open(tester);
        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
        await tester.enterText(inSearch(find.byType(EditableText)), 'pri');
        await tester.pumpAndSettle();
        await tester.tap(inSearch(find.text('Priya')));
        await tester.pumpAndSettle();
        expect(find.byType(AllDatesView), findsNothing);
        expect(find.text('8 of 10'), findsOneWidget);
      });

      testWidgets('D121 Cards goes back to the stack where it was', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, tenCards(), platform: platform);
        expect(
          tester.getSemantics(find.byTooltip('All dates')),
          isSemantics(isButton: true),
        );
        await _open(tester);
        expect(
          tester.getSemantics(find.byTooltip('Cards')),
          isSemantics(isButton: true),
        );
        await tester.tap(find.byTooltip('Cards'));
        await tester.pumpAndSettle();
        expect(find.byType(AllDatesView), findsNothing);
        expect(find.text('1 of 10'), findsOneWidget);
        expect(find.byTooltip('All dates'), findsOneWidget);
        semantics.dispose();
      });

      Future<void> atPriya(WidgetTester tester) async {
        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
        await tester.enterText(inSearch(find.byType(EditableText)), 'pri');
        await tester.pumpAndSettle();
        await tester.tap(inSearch(find.text('Priya')));
        await tester.pumpAndSettle();
        expect(find.text('8 of 10'), findsOneWidget);
      }

      Finder turningDeck() => find.descendant(
        of: find.byType(CardStack),
        matching: find.byWidgetPredicate(
          (widget) => widget is Transform && widget.origin != null,
        ),
      );

      double stackRight(WidgetTester tester) => tester
          .getTopRight(
            find
                .descendant(of: turningDeck(), matching: find.byType(Stack))
                .first,
          )
          .dx;

      testWidgets('D122 Cards turns in two pages: the card behind, then the '
          'stack at its card', (tester) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await atPriya(tester);
        final right = stackRight(tester);
        final behind = find.text('Zoë Priest').evaluate().length;
        await _open(tester);
        await tester.tap(find.byTooltip('Cards'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(find.text('Zoë Priest').evaluate().length, behind + 1);
        await tester.pump(const Duration(milliseconds: 80));
        expect(stackRight(tester), lessThan(right));
        await tester.pumpAndSettle();
        expect(find.text('Zoë Priest').evaluate().length, behind);
        expect(stackRight(tester), right);
        expect(find.text('8 of 10'), findsOneWidget);
      });

      testWidgets('D122 All dates: each month\'s open card slides down in, '
          'one month after another', (tester) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await tester.tap(find.byTooltip('All dates'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        final ann = tester.getTopLeft(inView('Ann')).dy;
        final ben = tester.getTopLeft(inView('Ben')).dy;
        await tester.pumpAndSettle();
        final annShift = tester.getTopLeft(inView('Ann')).dy - ann;
        final benShift = tester.getTopLeft(inView('Ben')).dy - ben;
        expect(annShift, greaterThan(0));
        expect(benShift, greaterThan(annShift));
      });

      testWidgets('D122 with Reduce Motion, the switch only fades', (
        tester,
      ) async {
        await pumpHome(tester, tenCards(), platform: platform);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await atPriya(tester);
        final right = tester.getTopRight(find.byType(CardStack)).dx;
        await tester.tap(find.byTooltip('All dates'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        final top = tester.getTopLeft(inView('Ann')).dy;
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(inView('Ann')).dy, top);
        await tester.tap(find.byTooltip('Cards'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.getTopRight(find.byType(CardStack)).dx, right);
        expect(
          stackRight(tester),
          tester.getTopRight(find.byType(CardStack)).dx,
        );
        await tester.pumpAndSettle();
        expect(find.text('8 of 10'), findsOneWidget);
      });
    });
  }
}
