import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/date_stack.dart';
import 'package:datebook/ui/core/ui/kind_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/harness.dart';

CardView teal(String id, String name, int day) => CardView(
  occasionId: id,
  kind: OccasionKind.birthday,
  names: [name],
  color: CardColor.values.first,
  on: LocalDate(2026, 12, day),
  daysAway: day,
  circles: const [],
);

/// Card shadows drawn outside any clip, which can fall on the card above.
/// Tests draw shadows unblurred, so they are found by colour.
int unclippedShadows(WidgetTester tester) {
  final canvas = TestRecordingCanvas();
  tester
      .renderObject(find.byType(DateStack))
      .paint(TestRecordingPaintingContext(canvas), Offset.zero);
  var depth = 0;
  var count = 0;
  for (final call in canvas.invocations) {
    switch (call.invocation.memberName) {
      case #save || #saveLayer:
        depth++;
      case #restore:
        depth--;
      case #drawRRect when depth == 0:
        final paint = call.invocation.positionalArguments[1] as Paint;
        if (paint.color.toARGB32() == AppShadows.card.first.color.toARGB32()) {
          count++;
        }
    }
  }
  return count;
}

void main() {
  testWidgets('D12 a tucked card keeps its shadow over the card above, so '
      'two cards of one colour stay apart', (tester) async {
    final cards = [teal('a', 'Aditi', 3), teal('b', 'Yo', 9)];
    await pumpComponent(
      tester,
      SingleChildScrollView(
        child: DateStack(
          cards: cards,
          open: DateStack.firstOpen(cards),
          onTap: (_) {},
        ),
      ),
    );

    expect(unclippedShadows(tester), cards.length);
  });

  testWidgets("D133 each row's countdown follows its kind icon, bare", (
    tester,
  ) async {
    final cards = [
      teal('a', 'Aditi', 3),
      teal('b', 'Yo', 9).copyWith(kind: OccasionKind.anniversary),
    ];
    await pumpComponent(
      tester,
      SingleChildScrollView(
        child: DateStack(
          cards: cards,
          open: DateStack.firstOpen(cards),
          onTap: (_) {},
        ),
      ),
    );

    final icons = find.byType(KindIcon);
    expect(
      [for (final e in icons.evaluate()) (e.widget as KindIcon).kind],
      [OccasionKind.birthday, OccasionKind.anniversary],
    );
    expect(
      tester.getCenter(icons.first).dx,
      lessThan(tester.getCenter(find.text('In 3 days')).dx),
    );
    expect(
      find.ancestor(of: icons.first, matching: find.byType(DecoratedBox)),
      findsNWidgets(
        find
            .ancestor(
              of: find.text('Aditi'),
              matching: find.byType(DecoratedBox),
            )
            .evaluate()
            .length,
      ),
    );
  });
}
