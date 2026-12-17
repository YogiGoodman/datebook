import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/routing/router.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/core/datebook_app.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/settings/widgets/settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fake_notification_service.dart';
import '../../../../testing/fakes/fake_system_settings_service.dart';

late FakeLibrary library;
late FakeNotificationService notifications;
late FakeSystemSettingsService systemSettings;

Future<void> pumpSettings(
  WidgetTester tester, {
  TargetPlatform platform = TargetPlatform.android,
  bool use24Hour = false,
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..alwaysUse24HourFormatTestValue = use24Hour
    ..textScaleFactorTestValue = textScale;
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
        notifications: notifications,
        systemSettings: systemSettings,
      ),
      child: const DatebookApp(),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(
    ProviderScope.containerOf(tester.element(find.byType(DatebookApp)))
        .read(routerProvider)
        .push(Routes.settings),
  );
  await tester.pumpAndSettle();
}

Iterable<String> digestRoutes() => notifications.pending.values
    .map((reminder) => reminder.route)
    .where((route) => route.contains('month='));

Iterable<String> nudgeRoutes() => notifications.pending.values
    .map((reminder) => reminder.route)
    .where((route) => route.contains('card='));

void main() {
  setUp(() {
    library = FakeLibrary()
      ..people['mum'] = aPerson(id: 'mum', remindDayBefore: true)
      ..occasions['birthday'] = anOccasion(id: 'birthday', month: 3)
      ..occasionPeople['birthday'] = ['mum'];
    notifications = FakeNotificationService()..allowed = true;
    systemSettings = FakeSystemSettingsService();
  });

  group('story 1', () {
    testWidgets('S1.1 the switch and the time in the locale format', (
      tester,
    ) async {
      await pumpSettings(tester);

      expect(find.text('Monthly digest'), findsOneWidget);
      expect(
        find.text('Arrives a week before each month that has dates'),
        findsOneWidget,
      );
      expect(find.text('Time'), findsOneWidget);
      expect(find.text('9:00 AM'), findsOneWidget);
    });

    testWidgets('S1.1 the time in 24-hour format', (tester) async {
      await pumpSettings(tester, platform: TargetPlatform.iOS, use24Hour: true);

      expect(find.text('09:00'), findsOneWidget);
    });

    testWidgets('S1.2 turning the digest off books no digests, keeps nudges', (
      tester,
    ) async {
      await pumpSettings(tester);
      expect(digestRoutes(), isNotEmpty);

      await tester.tap(find.text('Monthly digest'));
      await tester.pumpAndSettle();

      expect(library.settings['digest.enabled'], 'false');
      expect(digestRoutes(), isEmpty);
      expect(nudgeRoutes(), isNotEmpty);
      // The time waits, hidden, for the digest to come back.
      expect(find.text('Time'), findsNothing);
    });

    testWidgets('S1.3 iOS: a new time on the wheels rebooks at it', (
      tester,
    ) async {
      await pumpSettings(tester, platform: TargetPlatform.iOS);

      await tester.tap(find.text('Time'));
      await tester.pumpAndSettle();
      final hours = find.byType(CupertinoPicker).first;
      final extent = tester.widget<CupertinoPicker>(hours).itemExtent;
      await tester.drag(hours, Offset(0, -extent * 2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      final time = library.settings['digest.time']!;
      expect(time, isNot('09:00'));
      final hour = int.parse(time.substring(0, 2));
      expect(find.text('$hour:00 AM'), findsOneWidget);
      expect(notifications.pending.values.map((r) => r.fireAt.hour).toSet(), {
        hour,
      });
    });

    testWidgets('S1.3 Android: a new time in the picker rebooks at it', (
      tester,
    ) async {
      await pumpSettings(tester);

      await tester.tap(find.text('Time'));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), '7');
      await tester.enterText(fields.at(1), '30');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(library.settings['digest.time'], '07:30');
      expect(find.text('7:30 AM'), findsOneWidget);
      expect(
        notifications.pending.values
            .map((r) => (r.fireAt.hour, r.fireAt.minute))
            .toSet(),
        {(7, 30)},
      );
    });

    testWidgets('S1.4 notifications off shows the off state', (tester) async {
      notifications.allowed = false;

      await pumpSettings(tester);

      expect(find.text('Monthly digest is off'), findsOneWidget);
      expect(find.text('Notifications are off for Datebook.'), findsOneWidget);
      expect(find.text('Turn on notifications'), findsOneWidget);
      expect(find.byType(SwitchRow), findsNothing);
      expect(find.text('Time'), findsNothing);
    });

    testWidgets('S1.4 Turn on asks first; allowed, the switch returns', (
      tester,
    ) async {
      notifications.allowed = false;
      await pumpSettings(tester);

      await tester.tap(find.text('Turn on notifications'));
      await tester.pumpAndSettle();

      expect(notifications.permissionRequests, 1);
      expect(systemSettings.opened, 0);
      expect(find.text('Monthly digest'), findsOneWidget);
    });

    testWidgets('S1.4 once asked, Turn on opens the system page', (
      tester,
    ) async {
      notifications.allowed = false;
      library.settings[SettingsFlag.notificationsAsked.key] = 'true';
      await pumpSettings(tester);

      await tester.tap(find.text('Turn on notifications'));
      await tester.pumpAndSettle();
      expect(notifications.permissionRequests, 0);
      expect(systemSettings.opened, 1);

      // Turned on there, Settings shows it on return.
      notifications.allowed = true;
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Monthly digest'), findsOneWidget);
    });
  });

  testWidgets('S2.1 Export and the backup line', (tester) async {
    await pumpSettings(tester);

    final export = tester.widget<ListTile>(
      find.ancestor(of: find.text('Export'), matching: find.byType(ListTile)),
    );
    expect(export.enabled, isTrue);
    expect(export.onTap, isNotNull);
    expect(
      find.text(
        "Your phone's own backup already includes Datebook. "
        'Export makes a copy you can keep anywhere.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('S3.1 the version, the privacy line and the licences', (
    tester,
  ) async {
    await pumpSettings(tester);

    expect(find.text('Version'), findsOneWidget);
    expect(find.text('1.2.3'), findsOneWidget);
    expect(find.text('Nothing leaves your phone.'), findsOneWidget);

    await tester.ensureVisible(find.text('Open-source licences'));
    await tester.tap(find.text('Open-source licences'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });

  group('FR-001 one scrolling screen in grouped rows', () {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('${platform.name}, also at 200% text', (tester) async {
        await pumpSettings(tester, platform: platform, textScale: 2);

        expect(tester.takeException(), isNull);
        expect(
          find.descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(SingleChildScrollView),
          ),
          findsOneWidget,
        );
        expect(find.byType(FieldGroup), findsNWidgets(3));
        if (platform == TargetPlatform.iOS) {
          expect(find.byType(CupertinoListSection), findsNWidgets(3));
        }
      });
    }
  });

  testWidgets('FR-003 no theme, language, lead days or frequency', (
    tester,
  ) async {
    await pumpSettings(tester);

    expect(find.byType(SwitchRow), findsOneWidget);
    expect(find.byType(NavRow), findsNWidgets(5));
    for (final word in ['Theme', 'Appearance', 'Language', 'days before']) {
      expect(find.textContaining(word), findsNothing);
    }
  });

  testWidgets('Close returns to Coming up', (tester) async {
    await pumpSettings(tester, platform: TargetPlatform.iOS);

    await tester.tap(find.byType(BarCloseButton));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsNothing);
  });
}
