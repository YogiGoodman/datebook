import 'package:datebook/domain/contract/contacts_reader.dart';
import 'package:datebook/domain/contract/device_access.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/datebook_app.dart';
import 'package:datebook/ui/core/ui/preview_tile.dart';
import 'package:datebook/ui/import/widgets/import_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_contacts_service.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fixed_clock.dart';
import '../../circles/circles_harness.dart' show addCard;

final _contacts = <ContactEntry>[
  (
    id: '1',
    name: 'Sam Lee',
    dates: [
      (kind: OccasionKind.birthday, month: 3, day: 4, year: 1990),
      (kind: OccasionKind.anniversary, month: 6, day: 14, year: 2014),
    ],
    partners: ['Leah Lee'],
  ),
  (
    id: '2',
    name: 'Leah Lee',
    dates: [(kind: OccasionKind.anniversary, month: 6, day: 14, year: null)],
    partners: const [],
  ),
  (
    id: '3',
    name: 'Mum',
    dates: [(kind: OccasionKind.birthday, month: 12, day: 10, year: 1604)],
    partners: const [],
  ),
];

Future<void> _pump(
  WidgetTester tester,
  TargetPlatform platform,
  FakeContactsService contacts, {
  FakeLibrary? library,
}) async {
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
        library: library,
        clock: FixedClock(DateTime(2027, 1, 1, 12)),
        contacts: contacts,
      ),
      child: const DatebookApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _fromSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Import'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Import from Contacts'));
  await tester.pumpAndSettle();
}

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group(platform.name, () {
      testWidgets('008 S2.1 the welcome asks for Contacts only now, then '
          'shows the preview', (tester) async {
        final contacts = FakeContactsService(contacts: _contacts);
        await _pump(tester, platform, contacts);
        expect(contacts.prompts, 0);

        await tester.tap(find.text('Import from Contacts'));
        await tester.pumpAndSettle();

        expect(contacts.prompts, 1);
        expect(find.byType(ImportSheet), findsOneWidget);
        expect(find.text('From Contacts'), findsOneWidget);
        expect(find.byType(PreviewTile), findsNWidgets(3));
        expect(find.text('Add 3 cards'), findsOneWidget);
      });

      testWidgets('S1.3 Add saves the cards and Coming up shows them', (
        tester,
      ) async {
        final contacts = FakeContactsService(contacts: _contacts);
        await _pump(tester, platform, contacts);
        await tester.tap(find.text('Import from Contacts'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add 3 cards'));
        await tester.pumpAndSettle();
        expect(find.byType(ImportSheet), findsNothing);
        expect(find.text('Keep the dates that matter'), findsNothing);
      });

      testWidgets('S1.2 a contact already in Datebook starts unticked', (
        tester,
      ) async {
        final library = FakeLibrary();
        addCard(library, 'Mum', month: 12, day: 10);
        final contacts = FakeContactsService(
          status: DeviceAccess.allowed,
          contacts: _contacts,
        );
        await _pump(tester, platform, contacts, library: library);
        await _fromSettings(tester);
        expect(contacts.prompts, 0);
        expect(find.text('2 of 3 selected'), findsOneWidget);
        expect(find.text('Already in Datebook'), findsOneWidget);
      });

      testWidgets('012 Contacts with no dates says so', (tester) async {
        await _pump(
          tester,
          platform,
          FakeContactsService(status: DeviceAccess.allowed),
        );
        await _fromSettings(tester);
        expect(
          find.text('No birthdays or anniversaries in Contacts.'),
          findsOneWidget,
        );
      });

      testWidgets('008 S2.2 declining at the prompt does nothing more, and '
          'the welcome offers a first card', (tester) async {
        final contacts = FakeContactsService(answer: DeviceAccess.declined);
        await _pump(tester, platform, contacts);
        await tester.tap(find.text('Import from Contacts'));
        await tester.pumpAndSettle();

        expect(find.byType(ImportSheet), findsNothing);
        expect(find.text('Contacts is off for Datebook'), findsNothing);
        expect(find.text('Add your first card'), findsOneWidget);
        expect(
          find.text(
            'To import from Contacts, turn on Contacts for Datebook in '
            'Settings.',
          ),
          findsOneWidget,
        );
        expect(find.text('Import from Contacts'), findsNothing);
      });

      testWidgets('012 once declined, Import from Contacts says where to '
          'turn it on', (tester) async {
        final contacts = FakeContactsService(status: DeviceAccess.declined);
        await _pump(tester, platform, contacts);
        await _fromSettings(tester);

        expect(contacts.prompts, 0);
        expect(find.text('Contacts is off for Datebook'), findsOneWidget);
        await tester.tap(find.text('Open Settings'));
        await tester.pumpAndSettle();
        expect(contacts.settingsOpened, 1);
      });
    });
  }
}
