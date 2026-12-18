import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/config/dependencies.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/routing/router.dart';
import 'package:datebook/ui/card_detail/widgets/card_detail_screen.dart';
import 'package:datebook/ui/coming_up/widgets/card_stack.dart';
import 'package:datebook/ui/core/datebook_app.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/celebration.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/deck/riffle.dart';
import 'package:datebook/ui/core/ui/page_dots.dart';
import 'package:datebook/ui/settings/widgets/settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fake_notification_service.dart';
import '../../../../testing/fakes/fixed_clock.dart';

late FakeLibrary library;
late FixedClock clock;
late List<String> haptics;

void addCard(
  String name, {
  required int month,
  required int day,
  CardColor color = CardColor.peach,
}) {
  final id = name.toLowerCase();
  library
    ..people[id] = aPerson(id: id, name: name, color: color)
    ..occasions[id] = anOccasion(id: id, month: month, day: day, year: null)
    ..occasionPeople[id] = [id];
}

void addCards(int count) {
  for (var i = 0; i < count; i++) {
    addCard(
      'Person ${String.fromCharCode(65 + i)}',
      month: 1,
      day: i + 2,
      color: CardColor.values[i % CardColor.values.length],
    );
  }
}

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  bool reduceMotion = false,
  TargetPlatform platform = TargetPlatform.android,
  FakeNotificationService? notifications,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      disableAnimations: reduceMotion,
    );
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
    debugDefaultTargetPlatformOverride = null;
  });
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        // Null for the system's long-press feedback.
        haptics.add('${call.arguments}');
      }
      return null;
    },
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: fakeAppOverrides(
        library: library,
        clock: clock,
        notifications: notifications,
      ),
      child: const DatebookApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(DatebookApp)));
}

String dotsLabel(WidgetTester tester) =>
    tester.getSemantics(find.byType(PageDots)).label;

Future<void> swipe(WidgetTester tester, double dx) async {
  await tester.drag(find.byType(PageView), Offset(dx, 0));
  await tester.pumpAndSettle();
}

Finder cardLabelled(String start) =>
    find.bySemanticsLabel(RegExp('^${RegExp.escape(start)}'));

Color tint(WidgetTester tester) =>
    (tester
                .widget<AnimatedContainer>(
                  find
                      .descendant(
                        of: find.byType(Scaffold),
                        matching: find.byType(AnimatedContainer),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration)
        .color!;

Future<void> holdFront(WidgetTester tester) async {
  final hold = await tester.startGesture(
    tester.getCenter(find.byType(PageView)),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await hold.up();
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    library = FakeLibrary();
    clock = FixedClock(DateTime(2027, 1, 1, 12));
    haptics = [];
  });

  group('story 1', () {
    testWidgets('S1.1 the soonest date is in front', (tester) async {
      final semantics = tester.ensureSemantics();
      addCard('Mum', month: 1, day: 10);
      addCard('Sam', month: 1, day: 3);

      await pumpApp(tester);

      expect(dotsLabel(tester), 'Card 1 of 2');
      expect(cardLabelled('Sam,'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('S1.2 a date today is in front and reads "Today"', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      addCard('Sam', month: 1, day: 3);
      addCard('Mum', month: 1, day: 1);

      await pumpApp(tester);

      expect(find.bySemanticsLabel(RegExp(r'^Mum,.*, Today$')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('S1.3 midnight updates the countdown and the front card', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      clock.time = DateTime(2027, 1, 2, 23);
      addCard('Mum', month: 1, day: 3);
      addCard('Sam', month: 1, day: 10);
      await pumpApp(tester);
      expect(find.bySemanticsLabel(RegExp(r'^Mum,.*Tomorrow$')), findsOne);

      clock.time = DateTime(2027, 1, 3);
      await tester.pump(const Duration(hours: 1));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp(r'^Mum,.*Today$')), findsOne);

      clock.time = DateTime(2027, 1, 4);
      await tester.pump(const Duration(days: 1));
      await tester.pumpAndSettle();
      expect(cardLabelled('Sam,'), findsOneWidget);
      expect(dotsLabel(tester), 'Card 1 of 2');
      semantics.dispose();
    });
  });

  group('D131 balloons in the deck', () {
    /// How far each drawing of the balloons is through its rise, where 1
    /// is at rest; the deck draws a visible copy and an input copy.
    List<double> rises(WidgetTester tester) => [
      for (final paint
          in find
              .descendant(
                of: find.byType(CardBalloons),
                matching: find.byType(CustomPaint),
              )
              .evaluate())
        if ((paint.widget as CustomPaint).painter case final painter?
            when '${painter.runtimeType}' == '_BalloonsPainter')
          // The painter is private; its progress is what the card shows.
          ((painter as dynamic).progress as Animation<double>).value,
    ];

    setUp(() {
      addCard('Mum', month: 1, day: 1);
      library.settings['celebration.lastDay'] = '2027-01-01';
    });

    for (final (name, target) in [
      ('Today pill', find.byType(TodayPill)),
      ('balloons', null),
    ]) {
      testWidgets('S1.9 a tap on the $name replays the visible balloons', (
        tester,
      ) async {
        await pumpApp(tester);
        expect(rises(tester), everyElement(1.0));

        final card = tester.getRect(find.byType(DateCard).last);
        final at = name == 'balloons'
            ? Offset(card.right - 40, card.top + 100)
            : tester.getCenter(target!.hitTestable().first);
        Future<void> tapAndWatch() async {
          await tester.tapAt(at);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }

        await tapAndWatch();
        expect(rises(tester), hasLength(greaterThanOrEqualTo(2)));
        expect(rises(tester), everyElement(inExclusiveRange(0.0, 1.0)));
        expect(find.byType(CardDetailScreen), findsNothing);

        await tester.pumpAndSettle();
        expect(rises(tester), everyElement(1.0));
        await tapAndWatch();
        expect(
          rises(tester),
          everyElement(inExclusiveRange(0.0, 1.0)),
          reason: 'every tap replays',
        );
        await tester.pumpAndSettle();
      });
    }
  });

  group('story 2', () {
    setUp(() => addCards(5));

    testWidgets('S2.1 a swipe past half a page brings the next card', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      await swipe(tester, -200);

      expect(dotsLabel(tester), 'Card 2 of 5');
      semantics.dispose();
    });

    testWidgets('S2.1 a fling commits a short swipe', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      await tester.fling(find.byType(PageView), const Offset(-60, 0), 1500);
      await tester.pumpAndSettle();

      expect(dotsLabel(tester), 'Card 2 of 5');
      semantics.dispose();
    });

    testWidgets('S2.2 a short drag returns the card', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      await tester.timedDrag(
        find.byType(PageView),
        const Offset(-80, 0),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();

      expect(dotsLabel(tester), 'Card 1 of 5');
      semantics.dispose();
    });

    testWidgets('S2.3 the first card never wraps', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      await swipe(tester, 300);

      expect(dotsLabel(tester), 'Card 1 of 5');
      semantics.dispose();
    });

    testWidgets('S2.4 the dots move one card each way', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      final dots = tester.getCenter(find.byType(PageDots));

      await tester.tapAt(dots + const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(dotsLabel(tester), 'Card 2 of 5');

      await tester.tapAt(dots - const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(dotsLabel(tester), 'Card 1 of 5');
      semantics.dispose();
    });

    testWidgets('FR-003 each card is one sentence with Next and Previous', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      final node = tester.getSemantics(cardLabelled('Person A,'));
      expect(node.label, 'Person A, Birthday, Saturday, January 2, Tomorrow');
      final next = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Next card'),
      );
      final previous = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Previous card'),
      );
      final ids = node.getSemanticsData().customSemanticsActionIds!;
      expect(ids, contains(next));
      expect(ids, isNot(contains(previous)));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

      tester
          .renderObject(find.byType(PageView))
          .owner!
          .semanticsOwner!
          .performAction(node.id, SemanticsAction.customAction, next);
      await tester.pumpAndSettle();

      expect(dotsLabel(tester), 'Card 2 of 5');
      final second = tester.getSemantics(cardLabelled('Person B,'));
      expect(
        second.getSemanticsData().customSemanticsActionIds,
        containsAll([next, previous]),
      );
      semantics.dispose();
    });

    testWidgets('S2.6 passing half a page plays one light haptic and tints', (
      tester,
    ) async {
      await pumpApp(tester);
      final before = tint(tester);

      await swipe(tester, -200);

      expect(haptics, ['HapticFeedbackType.lightImpact']);
      expect(tint(tester), isNot(before));
    });

    testWidgets('dots move without a haptic', (tester) async {
      await pumpApp(tester);

      await tester.tapAt(
        tester.getCenter(find.byType(PageDots)) + const Offset(40, 0),
      );
      await tester.pumpAndSettle();

      expect(haptics, isEmpty);
    });

    testWidgets('S2.7 tapping the left pile brings the card back', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await swipe(tester, -200);

      await tester.tapAt(
        Offset(10, tester.getCenter(find.byType(PageView)).dy),
      );
      await tester.pumpAndSettle();

      expect(dotsLabel(tester), 'Card 1 of 5');
      semantics.dispose();
    });

    testWidgets('S2.8 a held card shows the pressed state', (tester) async {
      await pumpApp(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PageView)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        tester
            .widgetList<DateCard>(find.byType(DateCard))
            .where((c) => c.pressed),
        isNotEmpty,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('FR-002 four cards are drawn at rest', (tester) async {
      await pumpApp(tester);
      await swipe(tester, -200);

      final deck = tester
          .widgetList<DateCard>(find.byType(DateCard))
          .where((card) => card.physics is NeverScrollableScrollPhysics);
      expect(deck, hasLength(4));
    });
  });

  testWidgets('S2.5 more than seven cards show a counter', (tester) async {
    addCards(8);

    await pumpApp(tester);

    expect(find.text('1 of 8'), findsOneWidget);
  });

  group('story 3', () {
    setUp(() => addCards(3));

    testWidgets('S3.1 the closing card follows the last date', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      for (var i = 0; i < 3; i++) {
        await swipe(tester, -200);
      }

      expect(find.text("That's everyone for the next 12 months"), findsWidgets);
      expect(find.text('3 dates'), findsWidgets);
      expect(dotsLabel(tester), 'Card 3 of 3');
      semantics.dispose();
    });

    testWidgets('S3.2 Back to today returns to the first card', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      for (var i = 0; i < 3; i++) {
        await swipe(tester, -200);
      }

      await tester.tap(find.text('Back to today').last);
      await tester.pumpAndSettle();

      expect(dotsLabel(tester), 'Card 1 of 3');
      semantics.dispose();
    });

    testWidgets('S3.2 tapping Coming up while selected returns to the first', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await swipe(tester, -200);

      await tester.tap(find.text('Coming up'));
      await tester.pumpAndSettle();

      expect(dotsLabel(tester), 'Card 1 of 3');
      semantics.dispose();
    });

    testWidgets('S3.2 the riffle takes under 0.45s and lands with one haptic', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      for (var i = 0; i < 3; i++) {
        await swipe(tester, -200);
      }
      haptics.clear();

      await tester.tap(find.text('Back to today').last);
      await tester.pump();
      expect(find.byType(RiffleOverlay), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 449));
      await tester.pump(const Duration(milliseconds: 1));

      expect(find.byType(RiffleOverlay), findsNothing);
      expect(dotsLabel(tester), 'Card 1 of 3');
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      semantics.dispose();
    });

    testWidgets('S3.2 a long stack riffles at most eight cards', (
      tester,
    ) async {
      library = FakeLibrary();
      addCards(20);
      await pumpApp(tester);
      final controller = tester.widget<PageView>(find.byType(PageView));
      controller.controller!.jumpToPage(20);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Back to today').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));

      final overlay = tester.widget<RiffleOverlay>(find.byType(RiffleOverlay));
      expect(overlay.cards, hasLength(8));
      await tester.pumpAndSettle();
    });

    testWidgets('S3.2 an iOS status-bar tap riffles back', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await swipe(tester, -200);
      await swipe(tester, -200);

      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.statusBar.name,
        SystemChannels.statusBar.codec.encodeMethodCall(
          const MethodCall('handleScrollToTop'),
        ),
        (_) {},
      );
      await tester.pumpAndSettle();

      expect(dotsLabel(tester), 'Card 1 of 3');
      semantics.dispose();
    });

    testWidgets('S3.3 Reduce Motion cross-fades in 150ms instead', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, reduceMotion: true);
      for (var i = 0; i < 3; i++) {
        await swipe(tester, -200);
      }

      await tester.tap(find.text('Back to today').last);
      await tester.pump();

      expect(find.byType(RiffleOverlay), findsNothing);
      expect(find.byType(FadeTransition), findsWidgets);
      expect(dotsLabel(tester), 'Card 1 of 3');
      await tester.pump(AppMotion.fade);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(CardStack),
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
      semantics.dispose();
    });

    testWidgets('S3.4 a touch stops the riffle on the first card, silently', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      for (var i = 0; i < 3; i++) {
        await swipe(tester, -200);
      }
      haptics.clear();

      await tester.tap(find.text('Back to today').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final gesture = await tester.startGesture(const Offset(195, 400));
      await tester.pump();

      expect(find.byType(RiffleOverlay), findsNothing);
      expect(dotsLabel(tester), 'Card 1 of 3');
      await gesture.up();
      await tester.pumpAndSettle();
      expect(haptics, isEmpty);
      semantics.dispose();
    });
  });

  group('story 4', () {
    testWidgets('S4.1 no cards shows the empty card and no dots', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(find.text('Keep the dates that matter'), findsOneWidget);
      expect(find.text('Start with an empty card'), findsOneWidget);
      expect(find.text('Import'), findsOneWidget);
      expect(find.byType(PageDots), findsNothing);
    });

    testWidgets('S4.2 the first time, the stack nudges once', (tester) async {
      addCards(2);
      final container = await pumpApp(tester);
      final controller = tester
          .widget<CardStack>(find.byType(CardStack))
          .controller;

      expect(controller.page, 0);
      expect(
        await container
            .read(settingsRepositoryProvider)
            .readFlag(SettingsFlag.pagingSeen),
        isTrue,
      );
    });

    testWidgets('S4.2 the nudge moves the front card left', (tester) async {
      addCards(2);
      await tester.runAsync(() async {});
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: fakeAppOverrides(library: library, clock: clock),
          child: const DatebookApp(),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      await tester.pump(AppMotion.returnDuration ~/ 2);
      final controller = tester
          .widget<CardStack>(find.byType(CardStack))
          .controller;

      expect(controller.offset, greaterThan(0));
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
    });

    testWidgets('S4.2 a seen hint never nudges again', (tester) async {
      addCards(2);
      library.settings[SettingsFlag.pagingSeen.key] = 'true';
      await tester.pumpWidget(
        ProviderScope(
          overrides: fakeAppOverrides(library: library, clock: clock),
          child: const DatebookApp(),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      await tester.pump(AppMotion.returnDuration ~/ 2);

      expect(
        tester.widget<CardStack>(find.byType(CardStack)).controller.offset,
        0,
      );
    });

    testWidgets('S4.2 Reduce Motion skips the nudge but remembers it', (
      tester,
    ) async {
      addCards(2);
      final container = await pumpApp(tester, reduceMotion: true);

      expect(
        await container
            .read(settingsRepositoryProvider)
            .readFlag(SettingsFlag.pagingSeen),
        isTrue,
      );
    });

    testWidgets('one card never nudges', (tester) async {
      addCards(1);
      final container = await pumpApp(tester);

      expect(
        await container
            .read(settingsRepositoryProvider)
            .readFlag(SettingsFlag.pagingSeen),
        isFalse,
      );
    });
  });

  group('story 5', () {
    setUp(() {
      addCard('Ana', month: 1, day: 10);
      addCard('Ben', month: 3, day: 5);
      addCard('Cat', month: 3, day: 20);
      library.settings[SettingsFlag.pagingSeen.key] = 'true';
    });

    testWidgets('S5.1 a month route opens on its first card', (tester) async {
      final semantics = tester.ensureSemantics();
      final container = await pumpApp(tester);

      container.read(routerProvider).go('/coming-up?month=2027-03');
      await tester.pumpAndSettle();

      expect(dotsLabel(tester), 'Card 2 of 3');
      semantics.dispose();
    });

    testWidgets('S5.2 a card route opens on that card', (tester) async {
      final semantics = tester.ensureSemantics();
      final container = await pumpApp(tester);

      container.read(routerProvider).go('/coming-up?card=cat');
      await tester.pumpAndSettle();

      expect(dotsLabel(tester), 'Card 3 of 3');
      semantics.dispose();
    });
  });

  group('story 6', () {
    setUp(() => addCards(3));

    testWidgets('S6.1 a phone card is the width minus 28pt margins', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(tester.getSize(find.byType(PageView)).width, 334);
    });

    testWidgets('S6.2 a tablet card is centred at 430pt', (tester) async {
      await pumpApp(tester, size: const Size(1024, 1366));

      expect(tester.getSize(find.byType(PageView)).width, 430);
      expect(tester.getCenter(find.byType(PageView)).dx, 512);
    });

    testWidgets('S6.3 200% text on the smallest phone clips nothing', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(320, 568), textScale: 2);

      expect(tester.takeException(), isNull);
    });

    testWidgets('S6.4 under 480pt tall the card lies side by side', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(844, 390));

      expect(
        tester.widgetList<DateCard>(find.byType(DateCard)).first.sideBySide,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('FR-005 the bars', () {
    testWidgets('Settings and Add sit in the bottom bar, both enabled', (
      tester,
    ) async {
      await pumpApp(tester);

      IconButton button(String label) => tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(label),
          matching: find.byType(IconButton),
        ),
      );
      expect(button('Settings').onPressed, isNotNull);
      expect(button('Add a card').onPressed, isNotNull);
      expect(
        tester.getCenter(find.byTooltip('Settings')).dx,
        lessThan(tester.getCenter(find.byTooltip('Add a card')).dx),
      );
    });

    testWidgets('the top holds only Coming up | Circles', (tester) async {
      await pumpApp(tester);

      expect(find.text('Coming up'), findsOneWidget);
      expect(find.text('Circles'), findsOneWidget);
    });
  });

  testWidgets('uses the light page by default', (tester) async {
    await pumpApp(tester);

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppColors.pageLight,
    );
  });

  testWidgets('uses the dark page when the platform is dark', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await pumpApp(tester);

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppColors.pageDark,
    );
  });

  group('spec 006 story 2: options on hold', () {
    setUp(() => addCards(3));

    testWidgets('S2.4 Android: a tap outside the menu only closes it', (
      tester,
    ) async {
      await pumpApp(tester);

      await holdFront(tester);
      expect(find.text('Add to circle'), findsOneWidget);
      await tester.tapAt(
        tester.getTopLeft(find.byType(PageView)) + const Offset(60, 60),
      );
      await tester.pumpAndSettle();

      expect(find.text('Add to circle'), findsNothing);
      expect(find.byType(CardDetailScreen), findsNothing);
      expect(
        tester
            .widgetList<CardSurface>(find.byType(CardSurface))
            .where((surface) => surface.focused),
        isEmpty,
      );
    });

    testWidgets('S2.4 no focus ring after the menu closes by touch', (
      tester,
    ) async {
      await pumpApp(tester);

      await holdFront(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PageView));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BarCloseButton));
      await tester.pumpAndSettle();

      expect(find.text('Add to circle'), findsNothing);
      expect(
        tester
            .widgetList<CardSurface>(find.byType(CardSurface))
            .where((surface) => surface.focused),
        isEmpty,
      );
    });

    testWidgets('S2.3 Delete, confirmed, removes only that date', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      await holdFront(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text("Delete Person A's birthday?"), findsOneWidget);
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      expect(library.occasions.containsKey('person a'), isFalse);
      expect(library.people.containsKey('person a'), isTrue);
      expect(dotsLabel(tester), 'Card 1 of 2');
      expect(cardLabelled('Person B,'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('S2.3 Cancel deletes nothing', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      await holdFront(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(library.occasions, hasLength(3));
      expect(dotsLabel(tester), 'Card 1 of 3');
      semantics.dispose();
    });

    testWidgets('S2.1 iOS holds open the system menu and action sheet', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);

      await holdFront(tester);
      expect(find.text('Add to circle'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoActionSheet), findsOneWidget);
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      expect(library.occasions, hasLength(2));
    });

    testWidgets('a screen reader has Edit and Delete as card actions', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      final node = tester.getSemantics(cardLabelled('Person A,'));
      final delete = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Delete'),
      );
      final edit = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Edit'),
      );
      final ids = node.getSemanticsData().customSemanticsActionIds!;
      expect(ids, containsAll([edit, delete]));

      tester
          .renderObject(find.byType(PageView))
          .owner!
          .semanticsOwner!
          .performAction(node.id, SemanticsAction.customAction, delete);
      await tester.pumpAndSettle();

      expect(find.text("Delete Person A's birthday?"), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    addCards(3);
    await pumpApp(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  group('spec 008 welcome', () {
    testWidgets('008 S1.1 no cards shows the welcome card', (tester) async {
      await pumpApp(tester);

      expect(find.text('Keep the dates that matter'), findsOneWidget);
      expect(
        find.text('Add a birthday, an anniversary or a day to remember.'),
        findsOneWidget,
      );
      expect(find.text('Start with an empty card'), findsOneWidget);
      expect(find.text('No dates yet'), findsNothing);
      final import = find.ancestor(
        of: find.text('Import'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      expect(tester.widget<ButtonStyleButton>(import).onPressed, isNotNull);
    });

    testWidgets('008 S1.1 Import opens the same choice as Settings', (
      tester,
    ) async {
      await pumpApp(tester);

      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();

      expect(find.text('Import a file'), findsOneWidget);
      expect(find.text('Import from Calendar'), findsOneWidget);
      expect(find.text('Import from Contacts'), findsOneWidget);
    });

    testWidgets('008 S1.2 Start with an empty card opens the editor', (
      tester,
    ) async {
      await pumpApp(tester);

      await tester.tap(find.text('Start with an empty card'));
      await tester.pumpAndSettle();

      expect(find.text('New card'), findsOneWidget);
    });

    testWidgets('008 S1.3 nothing asks for a permission at launch', (
      tester,
    ) async {
      final notifications = FakeNotificationService();
      await pumpApp(tester, notifications: notifications);

      expect(find.text('Keep the dates that matter'), findsOneWidget);
      expect(notifications.permissionRequests, 0);
    });

    testWidgets(
      '008 FR-001 the welcome returns when the last card is deleted',
      (tester) async {
        addCards(1);
        await pumpApp(tester);
        expect(find.text('Keep the dates that matter'), findsNothing);

        await holdFront(tester);
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete').last);
        await tester.pumpAndSettle();

        expect(find.text('Keep the dates that matter'), findsOneWidget);
      },
    );

    testWidgets('008 FR-002 nothing about the welcome is stored', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.text('Start with an empty card'));
      await tester.pumpAndSettle();

      expect(library.settings, isEmpty);
    });
  });

  group('spec 009', () {
    testWidgets('009 the Settings button opens Settings', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('009 S1.4 Coming up says nothing when notifications are off', (
      tester,
    ) async {
      addCards(2);
      await pumpApp(tester, notifications: FakeNotificationService());

      expect(find.textContaining('notifications'), findsNothing);
      expect(find.text('Monthly digest is off'), findsNothing);
    });
  });
}
