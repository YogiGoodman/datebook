import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/routing/router.dart';
import 'package:datebook/ui/card_detail/widgets/card_detail_screen.dart';
import 'package:datebook/ui/card_editor/widgets/card_editor_screen.dart';
import 'package:datebook/ui/coming_up/widgets/coming_up_screen.dart';
import 'package:datebook/ui/core/datebook_app.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_hero.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/page_dots.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fake_share_service.dart';
import '../../../../testing/fakes/fixed_clock.dart';

late FakeLibrary library;

void addCard(
  String id,
  String person, {
  required int month,
  required int day,
  OccasionKind kind = OccasionKind.birthday,
  String? label,
  String? notes,
}) {
  library.people.putIfAbsent(
    person,
    () => aPerson(id: person, name: person).copyWith(notes: notes),
  );
  library
    ..occasions[id] = anOccasion(
      id: id,
      kind: kind,
      month: month,
      day: day,
      label: label,
    )
    ..occasionPeople[id] = [person];
}

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  bool reduceMotion = false,
  TargetPlatform platform = TargetPlatform.android,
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
  await tester.pumpWidget(
    ProviderScope(
      overrides: fakeAppOverrides(
        library: library,
        clock: FixedClock(DateTime(2027, 1, 1, 12)),
      ),
      child: const DatebookApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(DatebookApp)));
}

Future<void> openFront(WidgetTester tester) async {
  await tester.tap(find.byType(PageView));
  await tester.pumpAndSettle();
}

Finder inDetail(Finder finder) =>
    find.descendant(of: find.byType(CardDetailScreen), matching: finder);

String dotsLabel(WidgetTester tester) =>
    tester.getSemantics(find.byType(PageDots)).label;

Duration transitionOf(WidgetTester tester) =>
    ModalRoute.of(tester.element(find.byType(CardDetailScreen)))!
        .transitionDuration;

void main() {
  setUp(() {
    library = FakeLibrary();
    addCard('mum', 'Mum', month: 1, day: 10, notes: 'Likes tulips');
    addCard(
      'mum-name-day',
      'Mum',
      month: 3,
      day: 2,
      kind: OccasionKind.other,
      label: 'Name day',
    );
    addCard('sam', 'Sam', month: 2, day: 1);
  });

  group('story 1', () {
    testWidgets('S1.1 tapping the front card grows it into its detail', (
      tester,
    ) async {
      await pumpApp(tester);

      await tester.tap(find.byType(PageView));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CardHero), findsNWidgets(2));
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsOneWidget);
      expect(transitionOf(tester), AppMotion.expandDuration);
      expect(inDetail(find.text('Mum')), findsOneWidget);
      expect(find.text('Dates'), findsOneWidget);
      expect(find.text('Likes tulips'), findsOneWidget);
    });

    testWidgets('S1.2 Close shrinks it back into the stack', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await openFront(tester);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsNothing);
      expect(dotsLabel(tester), 'Card 1 of 3');
      semantics.dispose();
    });

    testWidgets('S1.2 the card shrinking back keeps its text styles', (
      tester,
    ) async {
      await pumpApp(tester);
      await openFront(tester);

      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Mid-flight the card draws in the overlay; without a Material there,
      // Flutter marks its text with yellow underlines.
      for (final text in tester.elementList(find.text('Mum'))) {
        expect(
          DefaultTextStyle.of(text).style.decoration,
          isNot(TextDecoration.underline),
        );
      }
      await tester.pumpAndSettle();
    });

    testWidgets('S1.2 Close is a labelled ✕ on the left on iOS (D96)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openFront(tester);

      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      semantics.dispose();
      await tester.tap(find.byIcon(CupertinoIcons.xmark));
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsNothing);
    });

    testWidgets('S1.2 system back closes it', (tester) async {
      await pumpApp(tester);
      await openFront(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsNothing);
      expect(find.byType(ComingUpScreen), findsOneWidget);
    });

    testWidgets('S1.2 swiping down past a quarter closes it', (tester) async {
      await pumpApp(tester);
      await openFront(tester);

      await tester.timedDrag(
        inDetail(find.text('Mum')),
        const Offset(0, 300),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsNothing);
    });

    testWidgets('S1.2 a short, slow swipe springs back', (tester) async {
      await pumpApp(tester);
      await openFront(tester);
      final rest = tester.getTopLeft(inDetail(find.text('Mum')));

      await tester.timedDrag(
        inDetail(find.text('Mum')),
        const Offset(0, 80),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsOneWidget);
      expect(tester.getTopLeft(inDetail(find.text('Mum'))), rest);
    });

    testWidgets('S1.2 a downward fling closes it', (tester) async {
      await pumpApp(tester);
      await openFront(tester);

      await tester.fling(inDetail(find.text('Mum')), const Offset(0, 60), 1500);
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsNothing);
    });

    testWidgets('S1.3 both of a person\'s dates, the opened one first', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await openFront(tester);

      final birthday = tester.getTopLeft(
        inDetail(find.bySemanticsLabel(RegExp(r'^Mum, Turns'))),
      );
      final nameDay = tester.getTopLeft(
        inDetail(find.bySemanticsLabel(RegExp(r'^Mum, Name day'))),
      );
      expect(birthday.dy, lessThan(nameDay.dy));
      expect(inDetail(find.bySemanticsLabel(RegExp(r'^Sam,'))), findsNothing);
      semantics.dispose();
    });

    testWidgets('S1.4 Reduce Motion cross-fades in 150ms with no hero', (
      tester,
    ) async {
      await pumpApp(tester, reduceMotion: true);

      await openFront(tester);

      expect(transitionOf(tester), AppMotion.fade);
      final heroMode = tester.widget<HeroMode>(
        find
            .ancestor(
              of: find.byType(CardDetailScreen),
              matching: find.byType(HeroMode),
            )
            .first,
      );
      expect(heroMode.enabled, isFalse);
    });

    testWidgets('the card\'s Open action opens the detail', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      final node = tester.getSemantics(find.bySemanticsLabel(RegExp(r'^Mum,')));

      tester
          .renderObject(find.byType(PageView))
          .owner!
          .semanticsOwner!
          .performAction(node.id, SemanticsAction.tap);
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('FR-003 the header, dates and notes are the only scroll view', (
    tester,
  ) async {
    await pumpApp(tester);
    await openFront(tester);

    final scrollables = find.descendant(
      of: find.byType(CardDetailScreen),
      matching: find.byType(Scrollable),
    );
    expect(scrollables, findsOneWidget);
    expect(
      find.descendant(of: scrollables, matching: find.text('Likes tulips')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: scrollables, matching: find.text('Dates')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: scrollables, matching: find.text('Mum')),
      findsOneWidget,
    );
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('FR-003 a long name scrolls away and a pull at the top closes '
        'on ${platform.name}', (tester) async {
      const name =
          'Maria Fernanda Isabel Cristina de los Angeles Gutierrez Montenegro '
          'y Valdes Arrieta Sotomayor Bellas';
      library = FakeLibrary();
      addCard('long', name, month: 1, day: 10, notes: 'Likes tulips');
      await pumpApp(tester, size: const Size(320, 568), platform: platform);
      await openFront(tester);
      final title = inDetail(find.text(name));
      final rest = tester.getTopLeft(title);

      await tester.drag(title, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(title).dy, lessThan(rest.dy));
      expect(find.byType(CardDetailScreen), findsOneWidget);

      await tester.drag(inDetail(find.text('Dates')), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(title), rest);
      expect(find.byType(CardDetailScreen), findsOneWidget);

      await tester.timedDrag(
        title,
        const Offset(0, 300),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CardDetailScreen), findsNothing);
    });
  }

  testWidgets('no notes, no notes heading', (tester) async {
    library = FakeLibrary();
    addCard('sam', 'Sam', month: 2, day: 1);
    await pumpApp(tester);
    await openFront(tester);

    expect(find.text('Notes'), findsNothing);
  });

  group('FR-001', () {
    testWidgets('a link opens the detail and Close lands on its card', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final container = await pumpApp(tester);

      container.read(routerProvider).go('/card/sam');
      await tester.pumpAndSettle();
      expect(find.byType(CardDetailScreen), findsOneWidget);
      expect(inDetail(find.text('Sam')), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(ComingUpScreen), findsOneWidget);
      expect(dotsLabel(tester), 'Card 2 of 3');
      semantics.dispose();
    });

    testWidgets('an unknown card lands on Coming up', (tester) async {
      final container = await pumpApp(tester);

      container.read(routerProvider).go('/card/gone');
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsNothing);
      expect(find.byType(ComingUpScreen), findsOneWidget);
    });
  });

  testWidgets('a deleted card leaves the detail', (tester) async {
    final container = await pumpApp(tester);
    await openFront(tester);

    await container.read(cardRepositoryProvider).deleteOccasion('mum');
    await tester.pumpAndSettle();

    expect(find.byType(CardDetailScreen), findsNothing);
    expect(find.byType(ComingUpScreen), findsOneWidget);
  });

  testWidgets('a screen reader cannot reach the stack underneath', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    expect(find.semantics.byLabel('Card 1 of 3'), findsOne);

    await openFront(tester);

    expect(find.semantics.byLabel('Card 1 of 3'), findsNothing);
    semantics.dispose();
  });

  group('story 2', () {
    testWidgets('S2.2 the detail has the four actions', (tester) async {
      await pumpApp(tester);
      await openFront(tester);

      for (final label in ['Edit', 'Add to circle', 'Share', 'Delete']) {
        expect(inDetail(find.byTooltip(label)), findsOneWidget);
      }
    });

    testWidgets('FR-006 Android: Close top left, Edit top right (D94)', (
      tester,
    ) async {
      await pumpApp(tester);
      await openFront(tester);

      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      final close = tester.getCenter(inDetail(find.byTooltip('Close')));
      final edit = tester.getCenter(inDetail(find.byTooltip('Edit')));
      expect(close.dx, lessThan(size.width / 2));
      expect(edit.dx, greaterThan(size.width / 2));
      expect(edit.dy, closeTo(close.dy, 1));
      final row = find.byType(CardActionsRow);
      expect(
        find.descendant(of: row, matching: find.byTooltip('Edit')),
        findsNothing,
      );
      for (final label in ['Add to circle', 'Share', 'Delete']) {
        expect(
          find.descendant(of: row, matching: find.byTooltip(label)),
          findsOneWidget,
        );
      }
    });

    testWidgets('the bar sits 16pt in, with room under it (D97)', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openFront(tester);

      final close = find.ancestor(
        of: find.byIcon(CupertinoIcons.xmark),
        matching: find.byType(IconButton),
      );
      final edit = find.widgetWithText(TextButton, 'Edit');
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      // The 48pt target pads the 44pt circle by 2pt on each side.
      expect(tester.getTopLeft(close).dx + 2, closeTo(16, 0.5));
      expect(size.width - tester.getTopRight(edit).dx, closeTo(16, 0.5));
      final photo = inDetail(find.byType(FaceSphere)).first;
      expect(
        tester.getTopLeft(photo).dy - tester.getBottomLeft(close).dy,
        greaterThanOrEqualTo(16),
      );
    });

    testWidgets('D99 the content slides under the bar, as Wallet', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(top: 47);
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openFront(tester);

      final list = inDetail(find.byType(ListView));
      final close = find.ancestor(
        of: find.byIcon(CupertinoIcons.xmark),
        matching: find.byType(IconButton),
      );
      // The list runs to the top of the card, under Close and Edit.
      expect(tester.getTopLeft(list).dy, lessThan(tester.getTopLeft(close).dy));
      // Close stays on top and tappable.
      expect(
        tester
            .hitTestOnBinding(tester.getCenter(close))
            .path
            .any(
              (entry) =>
                  entry.target is RenderObject &&
                  tester.renderObject(close) == entry.target,
            ),
        isTrue,
      );
    });

    testWidgets('FR-006 iOS: Close and Edit sit on containers (D97)', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openFront(tester);

      final close = find.ancestor(
        of: find.byIcon(CupertinoIcons.xmark),
        matching: find.byType(IconButton),
      );
      final edit = find.widgetWithText(TextButton, 'Edit');
      // The drawn shapes; their tap targets pad them out to 48.
      expect(
        tester.widget<IconButton>(close).style!.fixedSize!.resolve({}),
        const Size(44, 44),
      );
      expect(
        tester.widget<TextButton>(edit).style!.minimumSize!.resolve({}),
        const Size(44, 44),
      );
      expect(
        tester.widget<TextButton>(edit).style!.backgroundColor!.resolve({}),
        isNotNull,
      );
    });

    testWidgets('FR-006 iOS: ✕ Close and the word Edit at the top (D96)', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openFront(tester);

      expect(find.widgetWithText(TextButton, 'Close'), findsNothing);
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      final close = tester.getCenter(find.byIcon(CupertinoIcons.xmark));
      final edit = tester.getCenter(find.widgetWithText(TextButton, 'Edit'));
      expect(close.dx, lessThan(size.width / 2));
      expect(edit.dx, greaterThan(size.width / 2));

      await tester.tap(find.widgetWithText(TextButton, 'Edit'));
      await tester.pumpAndSettle();
      expect(find.byType(CardEditorScreen), findsOneWidget);
    });

    testWidgets('FR-002 Share hands a picture of this card to the share '
        'sheet', (tester) async {
      final container = await pumpApp(tester);
      await openFront(tester);
      final share = container.read(shareServiceProvider) as FakeShareService;

      await tester.tap(inDetail(find.byTooltip('Share')));
      await tester.pump();
      // Drawing and encoding the picture happen outside the test's clock.
      await tester.runAsync(() async {
        for (var i = 0; i < 100 && share.shared.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pumpAndSettle();

      expect(share.shared, hasLength(1));
      final file = share.shared.single;
      expect(file.name, 'Mum.png');
      expect(file.origin, isNotNull);
      expect(file.bytes.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
      // A PNG's header holds its width and height: 1080 by 1350, 4:5.
      final header = ByteData.sublistView(Uint8List.fromList(file.bytes));
      expect((header.getUint32(16), header.getUint32(20)), (1080, 1350));
      expect(find.text("Couldn't make the file. Try again."), findsNothing);
    });

    testWidgets('S2.3 Delete, confirmed, leaves the detail; the person '
        'and their other date stay', (tester) async {
      await pumpApp(tester);
      await openFront(tester);

      await tester.tap(inDetail(find.byTooltip('Delete')));
      await tester.pumpAndSettle();
      expect(find.text("Delete Mum's birthday?"), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsNothing);
      expect(library.occasions.containsKey('mum'), isFalse);
      expect(library.occasions.containsKey('mum-name-day'), isTrue);
      expect(library.people.containsKey('Mum'), isTrue);
      expect(find.text('Card deleted'), findsOneWidget);
    });

    testWidgets('S2.3 Cancel keeps the detail open', (tester) async {
      await pumpApp(tester);
      await openFront(tester);

      await tester.tap(inDetail(find.byTooltip('Delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsOneWidget);
      expect(library.occasions.containsKey('mum'), isTrue);
      expect(find.text('Card deleted'), findsNothing);
    });
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await openFront(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  group('FR-005 the title shows the whole name (D87)', () {
    for (final (size, scale) in [
      (const Size(390, 844), 1.0),
      (const Size(320, 568), 2.0),
    ]) {
      for (final name in [
        'Featherstonehaughwolfeschlegelstein',
        'Maria Fernanda Isabel Cristina de los Angeles Gutierrez Montenegro '
            'y Valdes Arrieta Sotomayor Bellas',
      ]) {
        testWidgets('${name.length} characters at ${size.width.toInt()} '
            'wide, ${scale}x', (tester) async {
          library = FakeLibrary();
          addCard('long', name, month: 1, day: 10);
          await pumpApp(tester, size: size, textScale: scale);
          await openFront(tester);

          final title = find.descendant(
            of: find.byType(CardDetailScreen),
            matching: find.text(name),
          );
          final paragraph = tester.renderObject<RenderParagraph>(title);
          expect(paragraph.maxLines, isNull);
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(
            tester.widget<Text>(title).style!.fontSize,
            greaterThanOrEqualTo(
              AppTypography.screenTitle.fontSize! * AppSizes.nameMinScale,
            ),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('200% text on a small phone does not overflow', (tester) async {
    await pumpApp(tester, size: const Size(320, 568), textScale: 2);
    await openFront(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(CardDetailScreen), findsOneWidget);
  });
}
