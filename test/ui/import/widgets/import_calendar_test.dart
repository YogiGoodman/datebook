import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/contract/device_access.dart';
import 'package:datebook/ui/core/datebook_app.dart';
import 'package:datebook/ui/core/ui/preview_tile.dart';
import 'package:datebook/ui/import/widgets/calendar_pick_sheet.dart';
import 'package:datebook/ui/import/widgets/import_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_calendar_service.dart';
import '../../../../testing/fakes/fixed_clock.dart';

FakeCalendarService _calendar({DeviceAccess status = DeviceAccess.notAsked}) =>
    FakeCalendarService(
      status: status,
      deviceCalendars: [
        (id: 'b', name: 'Birthdays'),
        (id: 'f', name: 'Family'),
        (id: 'w', name: 'Work'),
      ],
      events: {
        'f': [
          (eventId: '1', title: "Mum's birthday", month: 3, day: 10),
          (eventId: '2', title: 'Diwali party', month: 10, day: 20),
        ],
        'w': [(eventId: '3', title: 'Office anniversary', month: 5, day: 1)],
      },
    );

Future<void> _pump(
  WidgetTester tester,
  TargetPlatform platform,
  FakeCalendarService calendar,
) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() {
    tester.view.reset();
    debugDefaultTargetPlatformOverride = null;
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: fakeAppOverrides(
        clock: FixedClock(DateTime(2027, 1, 1, 12)),
        calendar: calendar,
      ),
      child: const DatebookApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Import'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Import from Calendar'));
  await tester.pumpAndSettle();
}

Finder _switchOf(String name) => find.descendant(
  of: find.ancestor(of: find.text(name), matching: find.byType(MergeSemantics)),
  matching: find.byType(CupertinoSwitch),
);

Future<void> _turnOn(WidgetTester tester, String name) async {
  final ios = _switchOf(name);
  await tester.tap(
    ios.evaluate().isNotEmpty
        ? ios
        : find.ancestor(
            of: find.text(name),
            matching: find.byType(SwitchListTile),
          ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group(platform.name, () {
      testWidgets('S3.1 asks only now, then offers calendars switched off, '
          'without Birthdays', (tester) async {
        final calendar = _calendar();
        await _pump(tester, platform, calendar);

        expect(calendar.prompts, 1);
        expect(find.byType(CalendarPickSheet), findsOneWidget);
        expect(find.text('Choose calendars'), findsOneWidget);
        expect(find.text('Family'), findsOneWidget);
        expect(find.text('Work'), findsOneWidget);
        expect(find.text('Birthdays'), findsNothing);
        expect(find.text('No calendars chosen'), findsOneWidget);
      });

      testWidgets('S3.1 the chosen calendars open as one preview', (
        tester,
      ) async {
        final calendar = _calendar(status: DeviceAccess.allowed);
        await _pump(tester, platform, calendar);
        await _turnOn(tester, 'Family');
        expect(find.text('1 calendar chosen'), findsOneWidget);
        await tester.tap(find.text('Show dates'));
        await tester.pumpAndSettle();

        expect(calendar.asked, ['f']);
        expect(find.byType(CalendarPickSheet), findsNothing);
        expect(find.byType(ImportSheet), findsOneWidget);
        expect(find.text('From Calendar'), findsOneWidget);
        expect(find.byType(PreviewTile), findsNWidgets(2));
        expect(find.text('Add 2 cards'), findsOneWidget);
      });

      testWidgets('012 once declined, Import from Calendar says where to '
          'turn it on', (tester) async {
        final calendar = _calendar(status: DeviceAccess.declined);
        await _pump(tester, platform, calendar);
        expect(calendar.prompts, 0);
        expect(find.text('Calendar is off for Datebook'), findsOneWidget);
        await tester.tap(find.text('Open Settings'));
        await tester.pumpAndSettle();
        expect(calendar.settingsOpened, 1);
      });
    });
  }
}
