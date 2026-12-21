import 'dart:async';

import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_hero.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/celebration.dart';
import 'package:datebook/ui/core/ui/circle_mark.dart';
import 'package:datebook/ui/core/ui/countdown_pill.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/date_tile.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/kind_icon.dart';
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
  bool sideBySide = false,
  bool riseBalloons = false,
  VoidCallback? onBalloonsRise,
  bool disableAnimations = false,
  bool settle = true,
}) => pumpComponent(
  tester,
  Center(
    child: SizedBox.fromSize(
      size: cardSize,
      child: DateCard(
        card: card,
        sideBySide: sideBySide,
        riseBalloons: riseBalloons,
        onBalloonsRise: onBalloonsRise,
      ),
    ),
  ),
  size: Size(cardSize.width + 56, cardSize.height + 80),
  textScale: textScale,
  disableAnimations: disableAnimations,
  settle: settle,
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

  group('D133 kind icon', () {
    for (final kind in OccasionKind.values) {
      testWidgets('$kind shows its icon before the countdown', (tester) async {
        await pumpCard(tester, mum().copyWith(kind: kind));

        final icon = find.descendant(
          of: find.byType(CountdownPill),
          matching: find.byType(KindIcon),
        );
        expect(icon, findsOneWidget);
        expect(tester.widget<KindIcon>(icon).kind, kind);
        expect(
          tester.getCenter(icon).dx,
          lessThan(tester.getCenter(find.textContaining('days')).dx),
        );
      });
    }

    testWidgets('on the day the icon moves into the Today pill', (
      tester,
    ) async {
      await pumpCard(tester, mum().copyWith(daysAway: 0));

      expect(
        find.descendant(
          of: find.byType(TodayPill),
          matching: find.byType(KindIcon),
        ),
        findsOneWidget,
      );
    });
  });

  group('D131 celebrating on the day', () {
    CardView today(OccasionKind kind) =>
        mum().copyWith(daysAway: 0, kind: kind);

    testWidgets('a birthday shows the pill and round balloons, and no candle', (
      tester,
    ) async {
      await pumpCard(tester, today(OccasionKind.birthday));

      expect(find.text('Today'), findsOneWidget);
      expect(
        tester.widget<TodayPill>(find.byType(TodayPill)).kind,
        OccasionKind.birthday,
      );
      expect(
        tester.widget<CardBalloons>(find.byType(CardBalloons)).shape,
        CelebrationShape.round,
      );
    });

    testWidgets('an anniversary celebrates with hearts', (tester) async {
      await pumpCard(tester, today(OccasionKind.anniversary));

      expect(
        tester.widget<TodayPill>(find.byType(TodayPill)).kind,
        OccasionKind.anniversary,
      );
      expect(
        tester.widget<CardBalloons>(find.byType(CardBalloons)).shape,
        CelebrationShape.heart,
      );
    });

    for (final kind in [OccasionKind.memorial, OccasionKind.other]) {
      testWidgets('$kind keeps only the tile', (tester) async {
        await pumpCard(tester, today(kind).copyWith(count: null));

        expect(find.text('Today'), findsOneWidget);
        expect(find.byType(TodayPill), findsNothing);
        expect(find.byType(CardBalloons), findsNothing);
      });
    }

    testWidgets('fits at 200% text with nothing overflowing', (tester) async {
      await pumpCard(tester, today(OccasionKind.anniversary), textScale: 2);

      expect(tester.takeException(), isNull);
      expect(find.byType(TodayPill), findsOneWidget);
    });

    testWidgets('another day has no celebration', (tester) async {
      await pumpCard(tester, mum());

      expect(find.byType(TodayPill), findsNothing);
      expect(find.byType(CardBalloons), findsNothing);
    });

    testWidgets('a short card keeps the pill without balloons', (tester) async {
      await pumpCard(
        tester,
        today(OccasionKind.birthday),
        cardSize: const Size(700, 320),
        sideBySide: true,
      );

      expect(find.byType(TodayPill), findsOneWidget);
      expect(find.byType(CardBalloons), findsNothing);
    });

    testWidgets('the balloons rise once and report it', (tester) async {
      var risen = 0;
      Future<void> pump() => pumpCard(
        tester,
        today(OccasionKind.birthday),
        riseBalloons: true,
        onBalloonsRise: () => risen++,
        settle: false,
      );
      await pump();
      await tester.pump();

      expect(risen, 1);
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpAndSettle();
      await pump();
      await tester.pumpAndSettle();

      expect(risen, 1);
    });

    testWidgets('a touch during the rise puts the balloons at rest', (
      tester,
    ) async {
      await pumpCard(
        tester,
        today(OccasionKind.birthday),
        riseBalloons: true,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.tap(find.byType(DateCard), warnIfMissed: false);
      await tester.pump();

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('with Reduce Motion the balloons are simply in place', (
      tester,
    ) async {
      var risen = 0;
      await pumpCard(
        tester,
        today(OccasionKind.birthday),
        riseBalloons: true,
        onBalloonsRise: () => risen++,
        disableAnimations: true,
        settle: false,
      );
      await tester.pump();

      expect(risen, 0);
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.byType(CardBalloons), findsOneWidget);
    });

    testWidgets('a tap on the Today pill replays the rise, not the card', (
      tester,
    ) async {
      var opened = 0;
      await pumpComponent(
        tester,
        Center(
          child: GestureDetector(
            onTap: () => opened++,
            child: SizedBox(
              width: 334,
              height: 557,
              child: DateCard(card: today(OccasionKind.birthday)),
            ),
          ),
        ),
        size: const Size(390, 640),
      );
      expect(tester.hasRunningAnimations, isFalse);

      await tester.tap(find.byType(TodayPill));
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.hasRunningAnimations, isTrue);
      expect(opened, 0);

      await tester.pumpAndSettle();
      await tester.tap(find.text('MJ'));
      expect(opened, 1);
    });

    testWidgets('a tap on the resting balloons replays the rise', (
      tester,
    ) async {
      await pumpCard(tester, today(OccasionKind.anniversary));
      final card = tester.getRect(find.byType(DateCard));

      await tester.tapAt(
        Offset(card.right - AppSizes.balloonsEnd - 30, card.top + 100),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('with Reduce Motion a replay fades the balloons in', (
      tester,
    ) async {
      await pumpCard(
        tester,
        today(OccasionKind.birthday),
        disableAnimations: true,
      );

      await tester.tap(find.byType(TodayPill));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pump(AppMotion.circleFade);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('the day\'s rise waits while another screen covers the card', (
      tester,
    ) async {
      var risen = 0;
      final navigator = GlobalKey<NavigatorState>();
      await pumpComponent(
        tester,
        Navigator(
          key: navigator,
          onGenerateInitialRoutes: (_, _) => [
            MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
          ],
        ),
      );
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => Center(
              child: SizedBox(
                width: 334,
                height: 557,
                child: DateCard(
                  card: today(OccasionKind.birthday),
                  riseBalloons: true,
                  onBalloonsRise: () => risen++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(risen, 1);

      // The same card built under a sheet waits for the sheet to close.
      risen = 0;
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
        ),
      );
      await tester.pumpAndSettle();
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(risen, 0, reason: 'already risen once');
    });

    testWidgets('a card built under another screen rises once it shows', (
      tester,
    ) async {
      var risen = 0;
      final navigator = GlobalKey<NavigatorState>();
      final rise = ValueNotifier(false);
      addTearDown(rise.dispose);
      await pumpComponent(
        tester,
        Navigator(
          key: navigator,
          onGenerateInitialRoutes: (_, _) => [
            MaterialPageRoute<void>(
              builder: (_) => Center(
                child: SizedBox(
                  width: 334,
                  height: 557,
                  child: ValueListenableBuilder(
                    valueListenable: rise,
                    builder: (_, value, _) => DateCard(
                      card: today(OccasionKind.birthday),
                      riseBalloons: value,
                      onBalloonsRise: () => risen++,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      unawaited(
        navigator.currentState!.push(
          ModalBottomSheetRoute<void>(
            builder: (_) => const SizedBox(height: 200),
            isScrollControlled: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // A card saved for today while the editor or a sheet is open.
      rise.value = true;
      await tester.pumpAndSettle();
      expect(risen, 0);

      navigator.currentState!.pop();
      await tester.pump();
      await tester.pump();
      expect(risen, 1);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('the day\'s rise waits for the card to fly back from its '
        'detail, so it plays whole', (tester) async {
      var risen = 0;
      final navigator = GlobalKey<NavigatorState>();
      final rise = ValueNotifier(false);
      addTearDown(rise.dispose);
      List<double> progress() => [
        for (final paint
            in find
                .descendant(
                  of: find.byType(CardBalloons),
                  matching: find.byType(CustomPaint),
                )
                .evaluate())
          if ((paint.widget as CustomPaint).painter case final painter?
              when '${painter.runtimeType}' == '_BalloonsPainter')
            ((painter as dynamic).progress as Animation<double>).value,
      ];
      await pumpComponent(
        tester,
        Navigator(
          key: navigator,
          observers: [HeroController()],
          onGenerateInitialRoutes: (_, _) => [
            MaterialPageRoute<void>(
              builder: (_) => Center(
                child: SizedBox(
                  width: 334,
                  height: 557,
                  child: CardHero(
                    occasionId: 'today',
                    child: ValueListenableBuilder(
                      valueListenable: rise,
                      builder: (_, value, _) => DateCard(
                        card: today(OccasionKind.birthday),
                        riseBalloons: value,
                        onBalloonsRise: () {
                          risen++;
                          rise.value = false;
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) =>
                const CardHero(occasionId: 'today', child: SizedBox.expand()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The card was edited to today from its detail.
      rise.value = true;
      await tester.pumpAndSettle();
      expect(risen, 0);

      navigator.currentState!.pop();
      await tester.pump();
      expect(risen, 0, reason: 'not while the card is in flight');
      expect(
        progress(),
        everyElement(0.0),
        reason: 'in flight the balloons wait at the bottom edge',
      );

      // The flight lands well within the rise.
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(risen, 1);
      expect(progress(), everyElement(inExclusiveRange(0.0, 1.0)));
    });

    testWidgets('a screen reader hears nothing new', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester, today(OccasionKind.birthday));

      expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
      handle.dispose();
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
