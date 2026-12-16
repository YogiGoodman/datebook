import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/circles/widgets/circle_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../circles_harness.dart';

late FakeLibrary library;

void main() {
  setUp(() {
    library = FakeLibrary();
    addCard(library, 'Ann', month: 1, day: 5);
    addCard(library, 'Ben', month: 2, day: 9);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group('on ${platform.name}', () {
      testWidgets('S3.2 Add to circle joins in three taps', (tester) async {
        library.circles['family'] = aCircle(id: 'family');
        await pumpHome(tester, library, platform: platform);

        await hold(tester, shownDeck); // 1
        await tester.tap(find.text('Add to circle')); // 2
        await tester.pumpAndSettle();
        await tester.tap(find.text('Family').last); // 3
        await tester.pumpAndSettle();

        expect(library.circleMembers['family'], ['Ann']);
        // The card now carries the circle's mark (D61).
        expect(find.text('Family'), findsWidgets);
      });

      testWidgets('D112 a ticked circle takes the person out when tapped', (
        tester,
      ) async {
        library
          ..circles['family'] = aCircle(id: 'family')
          ..circles['work'] = aCircle(id: 'work', name: 'Work', position: 1)
          ..circleMembers['family'] = ['Ann'];
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);

        await hold(tester, shownDeck);
        await tester.tap(find.text('Add to circle'));
        await tester.pumpAndSettle();

        final family = tester.getSemantics(
          find.bySemanticsLabel(RegExp('^Family')).last,
        );
        expect(family.flagsCollection.isSelected, isNotNull);
        expect(
          platform == TargetPlatform.iOS
              ? find.byIcon(CupertinoIcons.checkmark)
              : find.byIcon(Icons.check),
          findsOneWidget,
        );
        await tester.tap(find.text('Family').last);
        await tester.pumpAndSettle();
        expect(library.circleMembers['family'], isEmpty);
        // The person and the card stay.
        expect(library.people.keys, contains('Ann'));
        semantics.dispose();
      });

      testWidgets('D117 the list stays open for several ticks until Done', (
        tester,
      ) async {
        library
          ..circles['family'] = aCircle(id: 'family')
          ..circles['work'] = aCircle(id: 'work', name: 'Work', position: 1);
        await pumpHome(tester, library, platform: platform);

        await hold(tester, shownDeck);
        await tester.tap(find.text('Add to circle'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Family').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Work').last);
        await tester.pumpAndSettle();
        expect(library.circleMembers['family'], ['Ann']);
        expect(library.circleMembers['work'], ['Ann']);
        expect(
          platform == TargetPlatform.iOS
              ? find.byIcon(CupertinoIcons.checkmark)
              : find.byIcon(Icons.check),
          findsNWidgets(2),
        );

        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(find.text('Done'), findsNothing);
      });

      testWidgets('D112 New circle asks only for a name and stays put', (
        tester,
      ) async {
        await pumpHome(tester, library, platform: platform);

        await hold(tester, shownDeck);
        await tester.tap(find.text('Add to circle'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('New circle').last);
        await tester.pumpAndSettle();
        expect(find.text('Enter a name for this circle.'), findsOneWidget);
        expect(find.byType(CircleSheet), findsNothing);
        await tester.enterText(find.byType(EditableText), 'Book club');
        await tester.pump();
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        final circle = library.circles.values.single;
        expect(circle.name, 'Book club');
        expect(library.circleMembers[circle.id], ['Ann']);
        // Still on Coming up, on the same card.
        expect(find.text('Enter a name for this circle.'), findsNothing);
        expect(find.text('Ann'), findsWidgets);
      });

      testWidgets('D112 the name prompt can be cancelled', (tester) async {
        await pumpHome(tester, library, platform: platform);

        await hold(tester, shownDeck);
        await tester.tap(find.text('Add to circle'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('New circle').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel').last);
        await tester.pumpAndSettle();

        expect(library.circles, isEmpty);
      });

      testWidgets('D62 Add to circle in the opened card too', (tester) async {
        library.circles['family'] = aCircle(id: 'family');
        await pumpHome(tester, library, platform: platform);
        await tester.tap(shownDeck);
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Add to circle'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Family').last);
        await tester.pumpAndSettle();

        expect(library.circleMembers['family'], ['Ann']);
      });
    });
  }
}
