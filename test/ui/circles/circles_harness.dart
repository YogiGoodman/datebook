import 'package:datebook/ui/core/datebook_app.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/builders/builders.dart';
import '../../../testing/fakes/fake_app.dart';
import '../../../testing/fakes/fake_library.dart';
import '../../../testing/fakes/fixed_clock.dart';

/// A card for [person] on [month]/[day], no year.
void addCard(
  FakeLibrary library,
  String person, {
  required int month,
  required int day,
}) {
  library
    ..people[person] = aPerson(id: person, name: person)
    ..occasions['$person-birthday'] = anOccasion(
      id: '$person-birthday',
      month: month,
      day: day,
      year: null,
    )
    ..occasionPeople['$person-birthday'] = [person];
}

/// The whole app on 1 January 2027.
Future<ProviderContainer> pumpHome(
  WidgetTester tester,
  FakeLibrary library, {
  TargetPlatform platform = TargetPlatform.iOS,
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() {
    tester.view.reset();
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

Future<void> showCircles(WidgetTester tester) async {
  await tester.tap(find.text('Circles'));
  await tester.pumpAndSettle();
}

/// Finds a screen-reader node whose label starts with [start].
Finder labelled(String start) =>
    find.bySemanticsLabel(RegExp('^${RegExp.escape(start)}'));

/// Holds [target] long enough for the iOS system menu, or Android's.
Future<void> hold(WidgetTester tester, Finder target) async {
  final gesture = await tester.startGesture(tester.getCenter(target));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

/// The deck's input pages on the side that is shown.
Finder get shownDeck => find.byType(PageView).hitTestable();
