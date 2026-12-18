import 'dart:convert';

import 'package:datebook/ui/core/datebook_app.dart';
import 'package:datebook/ui/core/ui/preview_tile.dart';
import 'package:datebook/ui/import/widgets/import_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_file_pick_service.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fake_opened_file_service.dart';
import '../../../../testing/fakes/fixed_clock.dart';
import '../../circles/circles_harness.dart' show addCard;

const _csv = 'name,date\nMum,1966-03-10\nPriya,--08-12\nSam,1990-02-30\n';

Future<FakeFilePickService> _pump(
  WidgetTester tester,
  FakeLibrary library,
  TargetPlatform platform, {
  FakeOpenedFileService? openedFiles,
}) async {
  final files = FakeFilePickService();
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
        files: files,
        openedFiles: openedFiles,
      ),
      child: const DatebookApp(),
    ),
  );
  await tester.pumpAndSettle();
  return files;
}

Future<void> _openFile(
  WidgetTester tester,
  FakeFilePickService files,
  String name,
  List<int> bytes,
) async {
  files.next = (name: name, bytes: bytes);
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Import'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Import a file'));
  await tester.pumpAndSettle();
}

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group(platform.name, () {
      testWidgets('012 a file opens its preview with every card ticked', (
        tester,
      ) async {
        final files = await _pump(tester, FakeLibrary(), platform);
        await _openFile(tester, files, 'dates.csv', utf8.encode(_csv));

        expect(find.byType(ImportSheet), findsOneWidget);
        expect(find.text('From a file'), findsOneWidget);
        expect(find.byType(PreviewTile), findsNWidgets(2));
        expect(find.text('2 of 2 selected'), findsOneWidget);
        expect(find.text('Add 2 cards'), findsOneWidget);
        expect(find.text("1 entry couldn't be read"), findsOneWidget);
      });

      testWidgets('012 a likely duplicate starts unticked', (tester) async {
        final library = FakeLibrary();
        addCard(library, 'Mum', month: 3, day: 10);
        final files = await _pump(tester, library, platform);
        await _openFile(tester, files, 'dates.csv', utf8.encode(_csv));

        expect(find.text('Already in Datebook'), findsOneWidget);
        expect(find.text('1 of 2 selected'), findsOneWidget);
        await tester.tap(find.text('Select all'));
        await tester.pumpAndSettle();
        expect(find.text('2 of 2 selected'), findsOneWidget);
        await tester.tap(find.text('Select none'));
        await tester.pumpAndSettle();
        expect(find.text('0 of 2 selected'), findsOneWidget);
      });

      testWidgets('012 a tile toggles its tick', (tester) async {
        final files = await _pump(tester, FakeLibrary(), platform);
        await _openFile(tester, files, 'dates.csv', utf8.encode(_csv));

        await tester.tap(find.byType(PreviewTile).first);
        await tester.pumpAndSettle();
        expect(find.text('1 of 2 selected'), findsOneWidget);
        expect(find.text('Add 1 card'), findsOneWidget);
      });

      testWidgets('012 Add saves and shows the soonest card, with no note '
          '(D123)', (tester) async {
        final library = FakeLibrary();
        final files = await _pump(tester, library, platform);
        await _openFile(tester, files, 'dates.csv', utf8.encode(_csv));

        await tester.tap(find.text('Add 2 cards'));
        await tester.pumpAndSettle();

        expect(find.byType(ImportSheet), findsNothing);
        expect(
          library.people.values.map((p) => p.name),
          containsAll(['Mum', 'Priya']),
        );
        expect(find.text('Mum'), findsWidgets);
        expect(find.text('2 cards added'), findsNothing);
        // The notifications explanation follows, as after a first card (spec 007).
        expect(find.text('Not now'), findsOneWidget);
      });

      testWidgets('012 an unreadable file says what Datebook reads', (
        tester,
      ) async {
        final files = await _pump(tester, FakeLibrary(), platform);
        await _openFile(tester, files, 'photo.png', [1, 2, 3]);

        expect(
          find.textContaining("Datebook couldn't read this file"),
          findsOne,
        );
        expect(find.byType(PreviewTile), findsNothing);
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(find.byType(ImportSheet), findsNothing);
      });

      testWidgets('012 a cancelled pick stays in Settings', (tester) async {
        final files = await _pump(tester, FakeLibrary(), platform);
        files.next = null;
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import a file'));
        await tester.pumpAndSettle();

        expect(find.byType(ImportSheet), findsNothing);
        expect(find.text('Import'), findsOneWidget);
      });

      testWidgets('S2.1 a file opened from another app shows its preview', (
        tester,
      ) async {
        final opened = FakeOpenedFileService();
        await _pump(tester, FakeLibrary(), platform, openedFiles: opened);

        opened.open((name: 'dates.csv', bytes: utf8.encode(_csv)));
        await tester.pumpAndSettle();

        expect(find.byType(ImportSheet), findsOneWidget);
        expect(find.text('2 of 2 selected'), findsOneWidget);
      });

      testWidgets('S2.1 an opened file leaves the screen under it as it was', (
        tester,
      ) async {
        final opened = FakeOpenedFileService();
        await _pump(tester, FakeLibrary(), platform, openedFiles: opened);
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();

        opened.open((name: 'photo.png', bytes: [1, 2, 3]));
        await tester.pumpAndSettle();
        expect(
          find.textContaining("Datebook couldn't read this file"),
          findsOne,
        );
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();

        expect(find.text('Import'), findsOneWidget);
      });

      testWidgets('012 the Import choice says which files it reads', (
        tester,
      ) async {
        await _pump(tester, FakeLibrary(), platform);
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import'));
        await tester.pumpAndSettle();

        expect(find.textContaining('contact cards (vCard)'), findsOneWidget);
      });

      testWidgets('012 the choices run a file, Calendar, then Contacts', (
        tester,
      ) async {
        await _pump(tester, FakeLibrary(), platform);
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import'));
        await tester.pumpAndSettle();

        double top(String label) => tester.getTopLeft(find.text(label)).dy;
        expect(top('Import a file'), lessThan(top('Import from Calendar')));
        expect(
          top('Import from Calendar'),
          lessThan(top('Import from Contacts')),
        );
      });
    });
  }
}
