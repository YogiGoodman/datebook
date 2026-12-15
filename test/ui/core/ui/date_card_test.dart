import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/circle_mark.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/harness.dart';

CardView mum({List<CircleMark> circles = const []}) => CardView(
  occasionId: 'mum',
  kind: OccasionKind.birthday,
  names: const ['Mum Jones'],
  color: CardColor.peach,
  on: const LocalDate(2026, 12, 10),
  daysAway: 3,
  circles: circles,
  count: 60,
);

const family = CircleMark(name: 'Family', color: CardColor.sage);
const work = CircleMark(name: 'Work', color: CardColor.sky);

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

Future<void> pumpCard(
  WidgetTester tester,
  CardView card, {
  Size cardSize = const Size(334, 557),
  double textScale = 1,
}) => pumpComponent(
  tester,
  Center(
    child: SizedBox.fromSize(
      size: cardSize,
      child: DateCard(card: card),
    ),
  ),
  size: Size(cardSize.width + 56, cardSize.height + 80),
  textScale: textScale,
);

void main() {
  testWidgets('S1.6 shows every part of the card', (tester) async {
    await pumpCard(tester, mum());

    for (final text in ['In 3 days', 'Mum Jones', 'DEC', '10', 'Turns 60']) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.text('Birthday · Thursday'), findsOneWidget);
    expect(find.text('MJ'), findsOneWidget);
  });

  testWidgets('FR-006 no circle draws no mark', (tester) async {
    await pumpCard(tester, mum());

    expect(find.byType(CircleMarkLabel), findsNothing);
  });

  testWidgets('FR-006 one circle shows its name', (tester) async {
    await pumpCard(tester, mum(circles: [family]));

    expect(find.text('Family'), findsOneWidget);
  });

  testWidgets('FR-006 a second circle shows "+1"', (tester) async {
    await pumpCard(tester, mum(circles: [family, work]));

    expect(find.text('Family +1'), findsOneWidget);
  });

  testWidgets('S6.3 200% text on the smallest phone clips nothing', (
    tester,
  ) async {
    await pumpCard(
      tester,
      mum(circles: [family]),
      cardSize: const Size(264, 420),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(FaceSphere)).width,
      lessThan(tester.getSize(find.byType(DateCard)).width / 2),
    );
  });

  testWidgets('D04 card text meets contrast guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCard(tester, mum(circles: [family]));

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  test('D82 white initials pass 3:1 on every sphere', () {
    for (final swatch in CardPalette.values) {
      for (final brightness in Brightness.values) {
        for (final tone in swatch.sphere(brightness)) {
          expect(
            contrast(AppColors.sphereInitials, tone),
            greaterThanOrEqualTo(brightness == Brightness.light ? 3.9 : 6.8),
            reason: '${swatch.name} ${brightness.name}',
          );
        }
      }
    }
  });
}
