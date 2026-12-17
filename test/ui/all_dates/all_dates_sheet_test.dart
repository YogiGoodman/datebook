import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/all_dates/widgets/all_dates_sheet.dart';
import 'package:datebook/ui/card_detail/widgets/card_detail_screen.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/builders/builders.dart';
import '../../../testing/fakes/fake_library.dart';
import '../circles/circles_harness.dart';
import '../coming_up/widgets/search_test.dart' show tenCards;

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byTooltip('All dates'));
  await tester.pumpAndSettle();
}

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    final ios = platform == TargetPlatform.iOS;
    group(platform.name, () {
      testWidgets('S1.1 the calendar button opens All dates', (tester) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await _open(tester);
        expect(find.text('All dates'), findsOneWidget);
        expect(find.text('January'), findsOne);
        expect(find.text('February'), findsOne);
        expect(find.text('1 date'), findsWidgets);
      });

      testWidgets('S1.3 a month stacks its cards; the last shows its date', (
        tester,
      ) async {
        final library = FakeLibrary();
        addCard(library, 'Ann', month: 1, day: 5);
        addCard(library, 'Ben', month: 1, day: 9);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        expect(find.text('2 dates'), findsOneWidget);
        expect(find.text('Ann'), findsOneWidget);
        expect(find.text('Birthday · Jan 5'), findsOneWidget);
        expect(find.text('In 4 days'), findsOneWidget);
        // Ben is last, so his card is whole: the tile, the kind, the weekday.
        expect(find.text('Birthday · Jan 9'), findsNothing);
        expect(find.text('JAN'), findsWidgets);
        expect(find.text('Saturday'), findsWidgets);
        expect(
          tester.getTopLeft(find.text('Ben')).dy,
          greaterThan(tester.getTopLeft(find.text('Ann')).dy),
        );
      });

      testWidgets('S1.4 today says Today, tomorrow Tomorrow', (tester) async {
        final library = FakeLibrary();
        addCard(library, 'Ann', month: 1, day: 1);
        addCard(library, 'Ben', month: 1, day: 2);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        expect(find.text('Today'), findsOneWidget);
        expect(find.text('Tomorrow'), findsOneWidget);
      });

      testWidgets('29 February shows on the 28th in a common year', (
        tester,
      ) async {
        final library = FakeLibrary();
        addCard(library, 'Leap', month: 2, day: 29);
        addCard(library, 'Zed', month: 2, day: 28);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        expect(find.text('Birthday · Feb 28'), findsOneWidget);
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
        expect(find.text('Sam & Leah'), findsOneWidget);
        expect(find.text('SL'), findsWidgets);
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
        final row = labelled('Ann, Birthday, ');
        expect(row, findsOneWidget);
        expect(
          tester.getSemantics(row),
          isSemantics(isButton: true, hasTapAction: true, isExpanded: false),
        );
        expect(
          tester.getSemantics(labelled('Ben, Birthday, ')),
          isSemantics(isButton: false, hasTapAction: false, isExpanded: true),
        );
        expect(
          tester.getSemantics(find.text('January')),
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
        final annTop = tester.getTopLeft(find.text('Ann')).dy;
        final calTop = tester.getTopLeft(find.text('Cal')).dy;
        // Cal, the last, is open; Ann and Ben show their lines.
        expect(find.text('Birthday · Jan 12'), findsNothing);
        expect(find.text('Birthday · Jan 5'), findsOneWidget);

        await tester.tap(find.text('Ann'));
        await tester.pumpAndSettle();
        // Ann opens where she was and Cal folds, so only one card is whole.
        expect(find.byType(CardDetailScreen), findsNothing);
        expect(find.text('Birthday · Jan 5'), findsNothing);
        expect(find.text('Tuesday'), findsOneWidget);
        expect(find.text('Birthday · Jan 12'), findsOneWidget);
        expect(find.text('Saturday'), findsNothing);
        expect(tester.getTopLeft(find.text('Ann')).dy, closeTo(annTop, 8));
        expect(tester.getTopLeft(find.text('Cal')).dy, greaterThan(calTop));

        // Tapping the open card leaves it open.
        await tester.tap(find.text('Ann'));
        await tester.pumpAndSettle();
        expect(find.text('Tuesday'), findsOneWidget);

        await tester.tap(find.text('Ben'));
        await tester.pumpAndSettle();
        expect(find.text('Birthday · Jan 5'), findsOneWidget);
        expect(find.text('Birthday · Jan 9'), findsNothing);
        expect(find.text('Birthday · Jan 12'), findsOneWidget);
      });

      testWidgets('D119 the open card meets the next with no gap', (
        tester,
      ) async {
        final library = FakeLibrary();
        addCard(library, 'Ann', month: 1, day: 5);
        addCard(library, 'Ben', month: 1, day: 9);
        await pumpHome(tester, library, platform: platform);
        await _open(tester);
        await tester.tap(find.text('Ann'));
        await tester.pumpAndSettle();
        // Ben's card meets Ann's with no gap, and leaves her date tile whole.
        final tileBottom = tester.getBottomLeft(find.text('5')).dy;
        final benCardTop =
            tester.getTopLeft(find.text('Ben')).dy -
            AppSpacing.s -
            AppSpacing.xs;
        expect(benCardTop, greaterThan(tileBottom));
        expect(benCardTop - tileBottom, lessThan(AppSpacing.l));
      });

      testWidgets('S2.2 Close leaves the stack where it was', (tester) async {
        await pumpHome(tester, tenCards(), platform: platform);
        await _open(tester);
        await tester.tap(
          ios ? find.bySemanticsLabel('Close') : find.byTooltip('Close'),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AllDatesSheet), findsNothing);
        expect(find.text('1 of 10'), findsOneWidget);
      });
    });
  }
}
