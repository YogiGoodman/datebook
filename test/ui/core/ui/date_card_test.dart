import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/circle_mark.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/date_tile.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/harness.dart';

CardView mum({
  List<CircleMark> circles = const [],
  String name = 'Mum Jones',
}) => CardView(
  occasionId: 'mum',
  kind: OccasionKind.birthday,
  names: [name],
  color: CardColor.peach,
  on: const LocalDate(2026, 12, 10),
  daysAway: 3,
  circles: circles,
  count: 60,
);

const longName =
    'Maria Fernanda Isabel Cristina de los Angeles Gutierrez Montenegro y '
    'Valdes Arrieta Sotomayor Bellas';
const longWord = 'Featherstonehaughwolfeschlegelstein';

const family = CircleMark(id: 'family', name: 'Family', color: CardColor.sage);
const work = CircleMark(id: 'work', name: 'Work', color: CardColor.sky);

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

  group('D127 the day itself', () {
    DateTile tile(WidgetTester tester) =>
        tester.widget<DateTile>(find.byType(DateTile));
    CardSurface surface(WidgetTester tester) =>
        tester.widget<CardSurface>(find.byType(CardSurface));
    final ink = CardPalette.peach.ink(Brightness.light);
    final fill = CardPalette.peach.fill(Brightness.light);

    testWidgets('another day keeps the plain tile and no border', (
      tester,
    ) async {
      await pumpCard(tester, mum());

      expect(tile(tester).fill, isNot(ink));
      expect(surface(tester).edge, isNull);
    });

    testWidgets('on the day the tile turns to the ink and a birthday keeps '
        'a border in its own colour', (tester) async {
      await pumpCard(tester, mum().copyWith(daysAway: 0));

      expect(find.text('Today'), findsOneWidget);
      expect((tile(tester).fill, tile(tester).ink), (ink, fill));
      expect(surface(tester).edge, CardPalette.peach.accentLight);
      expect(surface(tester).edgeWidth, AppSizes.todayEdge);
    });

    testWidgets('an "In memory" day marks the tile without the border', (
      tester,
    ) async {
      await pumpCard(
        tester,
        mum().copyWith(daysAway: 0, kind: OccasionKind.memorial, count: null),
      );

      expect(tile(tester).fill, ink);
      expect(surface(tester).edge, isNull);
    });

    test('every border shows at least 3:1 against its card', () {
      for (final swatch in CardPalette.values) {
        for (final b in Brightness.values) {
          expect(
            contrast(swatch.accent(b), swatch.fill(b)),
            greaterThanOrEqualTo(3),
            reason: '${swatch.name} $b',
          );
        }
      }
    });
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

  group('D87 long names', () {
    RenderParagraph nameOf(WidgetTester tester, String name) =>
        tester.renderObject<RenderParagraph>(find.text(name));

    for (final size in [const Size(334, 557), const Size(264, 420)]) {
      testWidgets('S6.5 a 100-character name keeps the date row on the '
          '${size.width.toInt()}pt card', (tester) async {
        expect(longName.length, 100);
        await pumpCard(tester, mum(name: longName), cardSize: size);

        expect(tester.takeException(), isNull);
        final card = tester.getRect(find.byType(DateCard));
        expect(
          tester.getRect(find.text('Turns 60')).bottom,
          lessThanOrEqualTo(card.bottom - AppSpacing.l),
        );
        expect(
          tester.getSize(find.byType(FaceSphere)).width,
          inInclusiveRange(AppSizes.sphereMin, AppSizes.sphere - 1),
        );
        final paragraph = nameOf(tester, longName);
        expect(paragraph.maxLines, greaterThanOrEqualTo(AppSizes.nameLines));
        expect(paragraph.didExceedMaxLines, isTrue);
        expect(paragraph.text.toPlainText(), longName);
      });
    }

    testWidgets('a name that fits keeps the full sphere', (tester) async {
      await pumpCard(tester, mum());

      expect(tester.getSize(find.byType(FaceSphere)).width, AppSizes.sphere);
      expect(nameOf(tester, 'Mum Jones').didExceedMaxLines, isFalse);
    });

    testWidgets('S6.6 a word wider than the card shrinks to 75% at most', (
      tester,
    ) async {
      await pumpCard(tester, mum(name: longWord));

      expect(tester.takeException(), isNull);
      expect(
        tester.widget<Text>(find.text(longWord)).style!.fontSize,
        AppTypography.cardName.fontSize! * AppSizes.nameMinScale,
      );
    });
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
            greaterThanOrEqualTo(brightness == Brightness.light ? 3.9 : 6.1),
            reason: '${swatch.name} ${brightness.name}',
          );
        }
      }
    }
  });
}
