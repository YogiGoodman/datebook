import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/harness.dart';

const mum = CardView(
  occasionId: 'mum',
  kind: OccasionKind.birthday,
  names: ['Mum'],
  color: CardColor.peach,
  on: LocalDate(2027, 1, 10),
  daysAway: 9,
  circles: [],
);

const labels = ['Edit', 'Add to circle', 'Share', 'Delete'];

void main() {
  late List<CardAction> chosen;
  late List<bool> liftedValues;

  setUp(() {
    chosen = [];
    liftedValues = [];
  });

  Widget menu() => Center(
    child: CardActionsMenu(
      onSelected: chosen.add,
      builder: (context, {required lifted}) {
        liftedValues.add(lifted);
        return const SizedBox(width: 200, height: 200, child: Text('Card'));
      },
    ),
  );

  group('S2.1 the hold menu', () {
    testWidgets('Android: a Material menu, Delete last and red, '
        'unbuilt actions disabled', (tester) async {
      await pumpComponent(tester, menu());

      await tester.longPress(find.text('Card'));
      await tester.pumpAndSettle();

      final items = tester
          .widgetList<MenuItemButton>(find.byType(MenuItemButton))
          .toList();
      expect([for (final item in items) (item.child! as Text).data], labels);
      expect(
        [for (final item in items) item.onPressed != null],
        [true, false, false, true],
      );
      final error = Theme.of(tester.element(find.text('Card')))
          .colorScheme
          .error;
      expect(items.last.style!.foregroundColor!.resolve({}), error);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(chosen, [CardAction.delete]);
    });

    testWidgets('iOS: the system context menu lifts the visible card', (
      tester,
    ) async {
      await pumpComponent(tester, menu(), platform: TargetPlatform.iOS);
      expect(liftedValues.last, isFalse);

      // The system menu opens after an 800ms hold, longer than longPress.
      final hold = await tester.startGesture(
        tester.getCenter(find.text('Card').first),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await hold.up();
      await tester.pumpAndSettle();

      expect(liftedValues, contains(true));
      // The lifted card draws in the menu's overlay; without a Material
      // there, Flutter marks its text with yellow underlines.
      for (final text in tester.elementList(find.text('Card'))) {
        expect(
          DefaultTextStyle.of(text).style.decoration,
          isNot(TextDecoration.underline),
        );
      }
      final actions = tester
          .widgetList<CupertinoContextMenuAction>(
            find.byType(CupertinoContextMenuAction),
          )
          .toList();
      expect(actions, hasLength(4));
      expect(
        [for (final a in actions) a.onPressed != null],
        [true, false, false, true],
      );
      expect(actions.last.isDestructiveAction, isTrue);
      for (final label in labels) {
        expect(find.text(label), findsOneWidget);
      }

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(chosen, [CardAction.delete]);
      expect(find.byType(CupertinoContextMenuAction), findsNothing);
    });
  });

  testWidgets(
    'S2.2 the opened card has the same four, Edit and Delete enabled',
    (tester) async {
      await pumpComponent(
        tester,
        CardActionsRow(onSelected: chosen.add, ink: Colors.black),
      );

      final buttons = tester
          .widgetList<IconButton>(find.byType(IconButton))
          .toList();
      expect([for (final b in buttons) b.tooltip], labels);
      expect(
        [for (final b in buttons) b.onPressed != null],
        [true, false, false, true],
      );

      await tester.tap(find.byTooltip('Delete'));
      expect(chosen, [CardAction.delete]);
    },
  );

  group('S2.3 the confirmation', () {
    Future<Future<bool>> ask(
      WidgetTester tester,
      CardView card, {
      TargetPlatform platform = TargetPlatform.android,
    }) async {
      await pumpComponent(tester, const SizedBox.expand(), platform: platform);
      final answer = confirmDelete(
        tester.element(find.byType(SizedBox).last),
        card,
      );
      await tester.pumpAndSettle();
      return answer;
    }

    testWidgets('names what will be deleted; Cancel deletes nothing', (
      tester,
    ) async {
      final answer = await ask(tester, mum);

      expect(find.text("Delete Mum's birthday?"), findsOneWidget);
      expect(find.text("This can't be undone."), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(await answer, isFalse);
    });

    testWidgets('Delete confirms', (tester) async {
      final answer = await ask(tester, mum);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(await answer, isTrue);
    });

    testWidgets('tapping outside deletes nothing', (tester) async {
      final answer = await ask(tester, mum);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(await answer, isFalse);
    });

    testWidgets('D90 iOS confirms with an action sheet, Delete red', (
      tester,
    ) async {
      final answer = await ask(tester, mum, platform: TargetPlatform.iOS);

      final sheet = tester.widget<CupertinoActionSheet>(
        find.byType(CupertinoActionSheet),
      );
      expect(sheet.cancelButton, isNotNull);
      final delete = tester.widget<CupertinoActionSheetAction>(
        find.widgetWithText(CupertinoActionSheetAction, 'Delete'),
      );
      expect(delete.isDestructiveAction, isTrue);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(await answer, isTrue);
    });

    testWidgets('couples, days in memory and other dates read naturally', (
      tester,
    ) async {
      final cases = {
        mum.copyWith(kind: OccasionKind.anniversary, names: ['Sam', 'Leah']):
            "Delete Sam & Leah's anniversary?",
        mum.copyWith(kind: OccasionKind.memorial, names: ['Grandad']):
            'Delete the day in memory of Grandad?',
        mum.copyWith(kind: OccasionKind.other, label: 'Name day'):
            "Delete Mum's Name day?",
      };
      for (final MapEntry(key: card, value: title) in cases.entries) {
        final answer = await ask(tester, card);
        expect(find.text(title), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        await answer;
      }
    });
  });
}
