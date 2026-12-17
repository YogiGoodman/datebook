import 'package:datebook/domain/contract/device_access.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/datebook_app.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_contacts_service.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fake_phone_service.dart';
import '../../../../testing/fakes/fixed_clock.dart';

/// Sam's card today, 14 December; Lee's tomorrow. [kind] is Sam's card's.
FakeLibrary _library({
  OccasionKind kind = OccasionKind.birthday,
  bool withLeah = false,
}) {
  final library = FakeLibrary()
    ..people['sam'] = aPerson(id: 'sam', name: 'Sam').copyWith(contactId: 'c1')
    ..people['lee'] = aPerson(id: 'lee', name: 'Lee').copyWith(contactId: 'c3')
    ..occasions['o-sam'] = anOccasion(
      id: 'o-sam',
      kind: kind,
      month: 12,
      day: 14,
      year: null,
    )
    ..occasionPeople['o-sam'] = ['sam']
    ..occasions['o-lee'] = anOccasion(id: 'o-lee', month: 12, day: 15)
    ..occasionPeople['o-lee'] = ['lee'];
  if (withLeah) {
    library
      ..people['leah'] = aPerson(
        id: 'leah',
        name: 'Leah',
      ).copyWith(contactId: 'c2')
      ..occasionPeople['o-sam'] = ['sam', 'leah'];
  }
  return library;
}

Future<FakePhoneService> _pump(
  WidgetTester tester,
  TargetPlatform platform,
  FakeLibrary library, {
  DeviceAccess access = DeviceAccess.allowed,
  Map<String, String> phones = const {
    'c1': '+44 7700 900001',
    'c2': '+44 7700 900002',
    'c3': '+44 7700 900003',
  },
}) async {
  final phone = FakePhoneService();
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
        clock: FixedClock(DateTime(2026, 12, 14, 12)),
        contacts: FakeContactsService(status: access)..phones = phones,
        phone: phone,
      ),
      child: const DatebookApp(),
    ),
  );
  await tester.pumpAndSettle();
  return phone;
}

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group(platform.name, () {
      testWidgets('S4.1 on the day, Call and Message replace the detail; '
          'S4.2 each hands the number over', (tester) async {
        final phone = await _pump(tester, platform, _library());
        expect(find.text('Call').hitTestable(), findsOneWidget);
        expect(find.text('Message').hitTestable(), findsOneWidget);
        expect(
          tester
              .getSize(
                find
                    .ancestor(
                      of: find.text('Call'),
                      matching: find.byType(InkWell),
                    )
                    .first,
              )
              .height,
          greaterThanOrEqualTo(48),
        );

        await tester.tap(find.text('Call').hitTestable());
        await tester.pumpAndSettle();
        expect(phone.calls, ['+44 7700 900001']);
        await tester.tap(find.text('Message').hitTestable());
        await tester.pumpAndSettle();
        expect(phone.messages, ['+44 7700 900001']);
      });

      testWidgets('S4.3 without access or a number, no buttons', (
        tester,
      ) async {
        await _pump(
          tester,
          platform,
          _library(),
          access: DeviceAccess.declined,
        );
        expect(find.text('Call'), findsNothing);
      });

      testWidgets('S4.4 an "In memory" card has no buttons', (tester) async {
        await _pump(tester, platform, _library(kind: OccasionKind.memorial));
        expect(find.text('Call'), findsNothing);
      });

      testWidgets('S4.2 a shared card with two numbers asks which person', (
        tester,
      ) async {
        final phone = await _pump(
          tester,
          platform,
          _library(kind: OccasionKind.anniversary, withLeah: true),
        );
        await tester.tap(find.text('Call').hitTestable());
        await tester.pumpAndSettle();
        expect(find.text('Call Sam'), findsOneWidget);
        await tester.tap(find.text('Call Leah'));
        await tester.pumpAndSettle();
        expect(phone.calls, ['+44 7700 900002']);
      });

      testWidgets('S4.1 a screen reader gets Call and Message by name', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await _pump(tester, platform, _library());
        final node = tester.getSemantics(
          find.bySemanticsLabel(RegExp('^Sam')).first,
        );
        final ids = node.getSemanticsData().customSemanticsActionIds;
        for (final label in ['Call Sam', 'Message Sam']) {
          expect(
            ids,
            contains(
              CustomSemanticsAction.getIdentifier(
                CustomSemanticsAction(label: label),
              ),
            ),
          );
        }
        semantics.dispose();
      });
    });
  }
}
