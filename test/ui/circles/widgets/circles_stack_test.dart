import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/circles/widgets/circle_sheet.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/ui/circle_card.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/empty_card.dart';
import 'package:datebook/ui/core/ui/face_folder.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../circles_harness.dart';

late FakeLibrary library;

void addFamily() {
  library
    ..circles['family'] = aCircle(id: 'family')
    ..circleMembers['family'] = ['Ann', 'Ben'];
}

/// The opacity [child] is shown at, through every fade above it.
double opacityOf(WidgetTester tester, Finder child) => tester
    .widgetList<FadeTransition>(
      find.ancestor(of: child, matching: find.byType(FadeTransition)),
    )
    .fold(1, (opacity, fade) => opacity * fade.opacity.value);

void main() {
  setUp(() {
    library = FakeLibrary();
    addCard(library, 'Ann', month: 1, day: 5);
    addCard(library, 'Ben', month: 2, day: 9);
    addCard(library, 'Cal', month: 3, day: 1);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group('on ${platform.name}', () {
      testWidgets('S1.1 no circles cross-fades to the intro card', (
        tester,
      ) async {
        await pumpHome(tester, library, platform: platform);

        await tester.tap(find.text('Circles'));
        await tester.pump();
        await tester.pump(AppMotion.segmentFade ~/ 2);
        final intro = find.byType(EmptyCard);
        final fading = opacityOf(tester, intro);
        expect(fading, inExclusiveRange(0, 1));
        expect(
          opacityOf(tester, find.byType(DateCard).first),
          closeTo(1 - fading, 0.01),
        );
        await tester.pumpAndSettle();

        expect(opacityOf(tester, intro), 1);
        expect(
          find.text('Group the people you think of together'),
          findsOneWidget,
        );
        expect(find.widgetWithText(FilledButton, 'New circle'), findsOneWidget);
        expect(find.byType(CircleCard), findsNothing);
      });

      testWidgets('D49 the intro is the only mention until a circle exists', (
        tester,
      ) async {
        await pumpHome(tester, library, platform: platform);

        expect(find.textContaining('circle').hitTestable(), findsNothing);
        expect(find.byType(CircleCard), findsNothing);
      });

      testWidgets('FR-003 circles page and read as people do', (tester) async {
        addFamily();
        library
          ..circles['work'] = aCircle(id: 'work', name: 'Work', position: 1)
          ..circleMembers['work'] = ['Cal'];
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);

        final family = tester.getSemantics(
          labelled('Family, circle of 2 people'),
        );
        expect(
          family.getSemanticsData().customSemanticsActionIds,
          contains(
            CustomSemanticsAction.getIdentifier(
              const CustomSemanticsAction(label: 'Next card'),
            ),
          ),
        );
        await tester.drag(shownDeck, const Offset(-300, 0));
        await tester.pumpAndSettle();

        expect(labelled('Work, circle of 1 person'), findsOneWidget);
        final work = tester.getSemantics(labelled('Work, circle of 1 person'));
        // The closing card follows the last circle (D108).
        expect(
          work.getSemanticsData().customSemanticsActionIds,
          contains(
            CustomSemanticsAction.getIdentifier(
              const CustomSemanticsAction(label: 'Next card'),
            ),
          ),
        );
        semantics.dispose();
      });

      testWidgets('S3.3 deleting a circle keeps its people and cards', (
        tester,
      ) async {
        addFamily();
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);

        await hold(tester, shownDeck);
        await tester.tap(find.text('Delete circle'));
        await tester.pumpAndSettle();
        expect(find.text('Delete Family?'), findsOneWidget);
        expect(
          find.text("The people in it and their cards won't be deleted."),
          findsOne,
        );
        await tester.tap(find.text('Delete circle').last);
        await tester.pumpAndSettle();

        expect(library.circles, isEmpty);
        expect(library.people.keys, containsAll(['Ann', 'Ben', 'Cal']));
        expect(library.occasions, hasLength(3));
        expect(find.byType(EmptyCard), findsOneWidget);
        expect(find.text('Circle deleted'), findsOneWidget);
      });

      testWidgets('+ on Circles offers New card and New circle', (
        tester,
      ) async {
        addFamily();
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);

        await tester.tap(find.byTooltip('Add a card'));
        await tester.pumpAndSettle();
        expect(find.text('New card'), findsOneWidget);
        await tester.tap(find.text('New circle').hitTestable().last);
        await tester.pumpAndSettle();

        expect(find.byType(CircleSheet), findsOneWidget);
      });

      testWidgets('each side keeps its place across the switch', (
        tester,
      ) async {
        addFamily();
        final semantics = tester.ensureSemantics();
        await pumpHome(tester, library, platform: platform);
        await tester.drag(shownDeck, const Offset(-300, 0));
        await tester.pumpAndSettle();
        expect(labelled('Ben,'), findsOneWidget);

        await showCircles(tester);
        await tester.tap(find.text('Coming up'));
        await tester.pumpAndSettle();

        expect(labelled('Ben,'), findsOneWidget);
        semantics.dispose();
      });

      testWidgets('D107 a circle card names its next date', (tester) async {
        addFamily();
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);

        // 1 January 2027: Ann on 5 January is the soonest.
        expect(
          find.text("Ann's birthday is in 4 days").hitTestable(),
          findsOneWidget,
        );
      });

      testWidgets('D107 a day in memory reads respectfully', (tester) async {
        addFamily();
        library.occasions['Ann-birthday'] = library.occasions['Ann-birthday']!
            .copyWith(kind: OccasionKind.memorial);
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);

        expect(
          find.text('Remembering Ann in 4 days').hitTestable(),
          findsOneWidget,
        );
      });

      testWidgets('D107 an empty circle offers Add people', (tester) async {
        library.circles['family'] = aCircle(id: 'family');
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);

        expect(
          find.text('No one in this circle yet').hitTestable(),
          findsOneWidget,
        );
        await tester.tap(find.text('Add people').hitTestable());
        await tester.pumpAndSettle();
        expect(find.byType(CircleSheet), findsOneWidget);
        expect(find.text('Edit circle'), findsOneWidget);
      });

      testWidgets('D113 the empty folder opens Add people too', (tester) async {
        library.circles['family'] = aCircle(id: 'family');
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);

        await tester.tap(find.byType(FaceFolder).hitTestable());
        await tester.pumpAndSettle();

        expect(find.text('Edit circle'), findsOneWidget);
      });

      testWidgets('D108 after the last circle, Back to the first', (
        tester,
      ) async {
        addFamily();
        library
          ..circles['work'] = aCircle(id: 'work', name: 'Work', position: 1)
          ..circleMembers['work'] = ['Cal'];
        await pumpHome(tester, library, platform: platform);
        await showCircles(tester);
        for (var i = 0; i < 2; i++) {
          await tester.drag(shownDeck, const Offset(-300, 0));
          await tester.pumpAndSettle();
        }

        expect(
          find.text("That's all your circles").hitTestable(),
          findsOneWidget,
        );
        expect(find.text('2 circles').hitTestable(), findsOneWidget);
        // + already makes a circle, so the closing card doesn't (D114).
        expect(
          find.widgetWithText(TextButton, 'New circle').hitTestable(),
          findsNothing,
        );
        await tester.tap(find.text('Back to the first circle').hitTestable());
        await tester.pumpAndSettle();
        expect(
          find.text("That's all your circles").hitTestable(),
          findsNothing,
        );
      });
    });
  }
}
