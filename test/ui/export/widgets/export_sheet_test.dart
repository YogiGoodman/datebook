import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/datebook_app.dart';
import 'package:datebook/ui/core/ui/preview_tile.dart';
import 'package:datebook/ui/export/widgets/export_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fake_photo_repository.dart';
import '../../../../testing/fakes/fake_share_service.dart';
import '../../../../testing/fakes/fixed_clock.dart';
import '../../circles/circles_harness.dart' show addCard;

FakeLibrary _library() {
  final library = FakeLibrary();
  addCard(library, 'Ann', month: 1, day: 5);
  addCard(library, 'Ben', month: 2, day: 9);
  addCard(library, 'Cal', month: 3, day: 1);
  library
    ..people['Ann'] = library.people['Ann']!.copyWith(photoPath: 'ann.jpg')
    ..occasions['gd'] = anOccasion(
      id: 'gd',
      kind: OccasionKind.memorial,
      month: 4,
      day: 2,
      year: null,
    )
    ..occasionPeople['gd'] = ['Cal']
    ..circles['fam'] = aCircle(id: 'fam', name: 'Family')
    ..circleMembers['fam'] = ['Ann', 'Ben'];
  return library;
}

Future<(FakeShareService, FakePhotoRepository)> _pump(
  WidgetTester tester,
  TargetPlatform platform, {
  FakeLibrary? library,
}) async {
  final share = FakeShareService();
  final photos = FakePhotoRepository()..files['ann.jpg'] = [9, 9, 9];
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
        library: library ?? _library(),
        clock: FixedClock(DateTime(2027, 1, 1, 12)),
        photos: photos,
        share: share,
      ),
      child: const DatebookApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (share, photos);
}

Future<void> _choose(WidgetTester tester, String format) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Export'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(format));
  await tester.pumpAndSettle();
}

Finder _tiles() => find.byType(PreviewTile);

List<bool> _ticks(WidgetTester tester) => [
  for (final tile in tester.widgetList<PreviewTile>(_tiles())) tile.ticked,
];

Map<String, Object?> _json(List<int> bytes) => jsonDecode(
  utf8.decode(
    ZipDecoder().decodeBytes(bytes).findFile('datebook.json')!.content,
  ),
) as Map<String, Object?>;

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group('on ${platform.name}', () {
      testWidgets('013 Export opens the formats, each with its line', (
        tester,
      ) async {
        await _pump(tester, platform);
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Export'));
        await tester.pumpAndSettle();
        expect(find.text('Choose how to export your dates.'), findsOneWidget);
        expect(find.text('Datebook backup'), findsOneWidget);
        expect(
          find.text('Everything, to restore on another device'),
          findsOneWidget,
        );
        expect(find.text('Contact cards (vCard)'), findsOneWidget);
        expect(find.text('Calendar file (.ics)'), findsOneWidget);
        expect(find.text('Spreadsheet (CSV)'), findsOneWidget);
      });

      testWidgets('013 the grid opens with everything ticked', (tester) async {
        await _pump(tester, platform);
        await _choose(tester, 'Datebook backup');
        expect(find.byType(ExportSheet), findsOneWidget);
        expect(_ticks(tester), [true, true, true, true]);
        expect(find.text('4 of 4 selected'), findsOneWidget);
        expect(find.text('Export 4 cards'), findsOneWidget);
        expect(find.text('Select none'), findsOneWidget);
      });

      testWidgets('S1.1 Export shares datebook-YYYY-MM-DD.datebook', (
        tester,
      ) async {
        final (share, _) = await _pump(tester, platform);
        await _choose(tester, 'Datebook backup');
        await tester.tap(find.text('Export 4 cards'));
        await tester.pumpAndSettle();
        final file = share.shared.single;
        expect(file.name, 'datebook-2027-01-01.datebook');
        final json = _json(file.bytes);
        expect(json['occasions'], hasLength(4));
        expect(json['circles'], hasLength(1));
        expect(file.origin, isNotNull);
      });

      testWidgets('FR-003 photos go only with Include photos on', (
        tester,
      ) async {
        final (share, _) = await _pump(tester, platform);
        await _choose(tester, 'Datebook backup');
        expect(find.text('Include photos'), findsOneWidget);
        expect(
          find.text('Photos go wherever you send this file.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Export 4 cards'));
        await tester.pumpAndSettle();
        expect(
          ZipDecoder()
              .decodeBytes(share.shared.single.bytes)
              .files
              .map((f) => f.name),
          ['datebook.json'],
        );

        await tester.tap(
          find.byType(
            platform == TargetPlatform.iOS ? CupertinoSwitch : Switch,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Export 4 cards'));
        await tester.pumpAndSettle();
        final zip = ZipDecoder().decodeBytes(share.shared.last.bytes);
        expect(zip.findFile('photos/Ann.jpg')!.content, [9, 9, 9]);
      });

      testWidgets('S3.1 a circle filter ticks only its cards', (tester) async {
        await _pump(tester, platform);
        await _choose(tester, 'Spreadsheet (CSV)');
        expect(find.text('Include photos'), findsNothing);
        await tester.tap(find.text('Family'));
        await tester.pumpAndSettle();
        expect(_ticks(tester), [true, true, false, false]);
        expect(find.text('Export 2 cards'), findsOneWidget);

        await tester.tap(_tiles().at(2));
        await tester.pumpAndSettle();
        expect(_ticks(tester), [true, true, true, false]);

        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();
        expect(_ticks(tester), [true, true, true, true]);
      });

      testWidgets('013 choosing a circle keeps the chips still', (
        tester,
      ) async {
        await _pump(tester, platform);
        await _choose(tester, 'Spreadsheet (CSV)');
        final chips = find.byType(ChoiceChip);
        final before = [
          for (final e in chips.evaluate())
            tester.getRect(find.byWidget(e.widget)),
        ];
        await tester.tap(find.text('Family'));
        await tester.pumpAndSettle();
        final after = [
          for (final e in chips.evaluate())
            tester.getRect(find.byWidget(e.widget)),
        ];
        expect(after, before);
      });

      testWidgets('013 vCard says how many days it leaves out', (tester) async {
        final (share, _) = await _pump(tester, platform);
        await _choose(tester, 'Contact cards (vCard)');
        expect(
          find.text("1 In memory or other day isn't in vCard files"),
          findsOneWidget,
        );
        await tester.tap(find.text('Export 4 cards'));
        await tester.pumpAndSettle();
        expect(share.shared.single.name, 'datebook-2027-01-01.vcf');
        expect(
          'BEGIN:VCARD'.allMatches(utf8.decode(share.shared.single.bytes)),
          hasLength(3),
        );
      });

      testWidgets('013 Select none dims Export', (tester) async {
        final (share, _) = await _pump(tester, platform);
        await _choose(tester, 'Calendar file (.ics)');
        await tester.tap(find.text('Select none'));
        await tester.pumpAndSettle();
        expect(find.text('0 of 4 selected'), findsOneWidget);
        await tester.tap(find.text('Export'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(share.shared, isEmpty);
      });
    });
  }
}
