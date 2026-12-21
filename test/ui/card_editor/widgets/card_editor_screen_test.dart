import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/models/animal_face.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/routing/router.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/card_editor/widgets/animal_sheet.dart';
import 'package:datebook/ui/card_editor/widgets/card_editor_screen.dart';
import 'package:datebook/ui/card_editor/widgets/editor_fields.dart';
import 'package:datebook/ui/card_editor/widgets/editor_header.dart';
import 'package:datebook/ui/core/datebook_app.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/page_dots.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fake_notification_service.dart';
import '../../../../testing/fakes/fake_photo_repository.dart';
import '../../../../testing/fakes/fixed_clock.dart';

late FakeLibrary library;
late List<String> haptics;
late FakeNotificationService notifications;
late FakePhotoRepository photos;

void addCard(String id, String person, {required int month, required int day}) {
  library
    ..people[person] = aPerson(id: person, name: person)
    ..occasions[id] = anOccasion(id: id, month: month, day: day, year: null)
    ..occasionPeople[id] = [person];
}

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  TargetPlatform platform = TargetPlatform.android,
  Brightness brightness = Brightness.light,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..platformBrightnessTestValue = brightness;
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
        haptics.add('${call.arguments}');
      }
      return null;
    },
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: fakeAppOverrides(
        library: library,
        notifications: notifications,
        photos: photos,
        clock: FixedClock(DateTime(2027, 1, 1, 12)),
      ),
      child: const DatebookApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(DatebookApp)));
}

Future<void> openNew(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Add a card'));
  await tester.pumpAndSettle();
}

/// Edits the front card through its screen reader action.
Future<void> editFront(WidgetTester tester, String name) async {
  final node = tester.getSemantics(cardLabelled('$name,'));
  tester
      .renderObject(find.byType(PageView).first)
      .owner!
      .semanticsOwner!
      .performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Edit'),
        ),
      );
  await tester.pumpAndSettle();
}

/// Picks [day], [monthsOn] months after the one shown: in Material's
/// calendar for a date with a year, or in the Month and Day menus without
/// one (D99).
Future<void> pickMaterial(
  WidgetTester tester, {
  required int monthsOn,
  required int day,
}) async {
  if (find.byType(DatePickerDialog).evaluate().isEmpty) {
    final month = wheel(tester, 0);
    await turnWheel(tester, 0, (month.selectedItem + monthsOn) % 12);
    await turnWheel(tester, 1, day - 1);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    return;
  }
  for (var i = 0; i < monthsOn; i++) {
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
  }
  await tester.tap(
    find.descendant(of: find.byType(Dialog), matching: find.text('$day')),
  );
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

/// Android's month (0) or day (1) wheel without a year (D99).
FixedExtentScrollController wheel(WidgetTester tester, int index) =>
    tester
            .widget<ListWheelScrollView>(
              find.byType(ListWheelScrollView).at(index),
            )
            .controller!
        as FixedExtentScrollController;

Future<void> turnWheel(WidgetTester tester, int index, int item) async {
  wheel(tester, index).jumpToItem(item);
  await tester.pumpAndSettle();
}

Finder cardLabelled(String start) =>
    find.bySemanticsLabel(RegExp('^${RegExp.escape(start)}'));

/// Lines each laid-out [text] takes; more lines than words means a word
/// was broken.
List<int> linesOf(WidgetTester tester, String text) => [
  for (final paragraph in tester.renderObjectList<RenderParagraph>(
    find.descendant(
      of: find.byType(EditorHeader),
      matching: find.byType(RichText),
    ),
  ))
    if (paragraph.text.toPlainText() == text)
      {
        for (final box in paragraph.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: text.length),
        ))
          box.top.round(),
      }.length,
];

Finder inEditor(Finder finder) =>
    find.descendant(of: find.byType(CardEditorScreen), matching: finder);

Future<void> tapInEditor(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Opens the sphere's sheet on a card that offers animals and picks the
/// photo picker (spec 020 story 1.2).
Future<void> choosePhotoInSheet(WidgetTester tester) async {
  await tapInEditor(tester, find.bySemanticsLabel('Choose a photo or animal'));
  await tester.tap(find.text('Choose a photo'));
  await tester.pumpAndSettle();
}

/// Opens the animal sheet from a card with no photo.
Future<void> openAnimals(WidgetTester tester) async {
  await tapInEditor(tester, find.bySemanticsLabel('Choose a photo or animal'));
  await tester.tap(find.text('Choose an animal'));
  await tester.pumpAndSettle();
}

String? editorPhoto(WidgetTester tester) =>
    tester.widget<FaceSphere>(inEditor(find.byType(FaceSphere))).photo;

Future<void> chooseKind(WidgetTester tester, String to) async {
  await tapInEditor(tester, find.byType(KindField));
  await tester.tap(find.text(to).last);
  await tester.pumpAndSettle();
}

Future<void> nameAndDate(WidgetTester tester, String name) async {
  await tester.enterText(nameField, name);
  await tapInEditor(tester, find.text('Add the date'));
  await pickMaterial(tester, monthsOn: 0, day: 3);
}

Future<void> save(WidgetTester tester) async {
  await tester.tap(find.byType(BarSaveButton));
  await tester.pumpAndSettle();
}

/// The editor's Cancel, the ✕ on either platform (D96).
Finder get cancelButton => find.byType(BarCloseButton);

Finder get nameField => find.widgetWithText(TextField, 'Name');

String dotsLabel(WidgetTester tester) =>
    tester.getSemantics(find.byType(PageDots)).label;

void main() {
  setUp(() {
    library = FakeLibrary();
    haptics = [];
    // Story 4 turns this off to see the explanation.
    notifications = FakeNotificationService()..allowed = true;
    photos = FakePhotoRepository();
    addCard('pat', 'Pat', month: 1, day: 5);
    addCard('sam', 'Sam', month: 2, day: 1);
  });

  group('story 1', () {
    testWidgets('S1.1 + to a saved birthday, brought to the front', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      await openNew(tester);
      await tester.enterText(nameField, 'Mum');
      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();
      await pickMaterial(tester, monthsOn: 11, day: 10);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.byType(CardEditorScreen), findsNothing);
      final mum = library.people.values.singleWhere((p) => p.name == 'Mum');
      final occasionId = library.occasionPeople.entries
          .singleWhere((entry) => entry.value.contains(mum.id))
          .key;
      expect(library.occasions[occasionId]!.kind, OccasionKind.birthday);
      expect(
        (
          library.occasions[occasionId]!.month,
          library.occasions[occasionId]!.day,
        ),
        (12, 10),
      );
      expect(dotsLabel(tester), 'Card 3 of 3');
      expect(cardLabelled('Mum,'), findsOneWidget);
      expect(haptics, contains('HapticFeedbackType.successNotification'));
      semantics.dispose();
    });

    testWidgets('S1.2 Save is dimmed and announced so until name and date', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await openNew(tester);

      Opacity saveOpacity() => tester.widget<Opacity>(
        find.ancestor(of: find.text('Save'), matching: find.byType(Opacity)),
      );
      expect(saveOpacity().opacity, 0.4);
      expect(
        tester.getSemantics(find.text('Save')),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );

      await tester.enterText(nameField, 'Mum');
      await tester.pump();
      expect(saveOpacity().opacity, 0.4);

      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();
      await pickMaterial(tester, monthsOn: 0, day: 3);
      expect(saveOpacity().opacity, 1);
      expect(
        tester.getSemantics(find.text('Save')),
        isSemantics(isEnabled: true),
      );
      semantics.dispose();
    });

    testWidgets('S1.3 a new card is a birthday with no year', (tester) async {
      await pumpApp(tester);
      await openNew(tester);

      expect(find.text('New card'), findsOneWidget);
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Include the year'),
            )
            .value,
        isFalse,
      );
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('S1.4 Android: Month and Day wheels, no year (D99)', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);

      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsNothing);
      expect(find.byType(ListWheelScrollView), findsNWidgets(2));
      expect(find.textContaining('202'), findsNothing);
      // A real drag turns the month wheel, with the selection click.
      haptics.clear();
      await tester.drag(
        find.byType(ListWheelScrollView).first,
        const Offset(0, -AppSizes.minTarget * 1.2),
      );
      await tester.pumpAndSettle();
      expect(wheel(tester, 0).selectedItem, 1);
      expect(haptics, contains('HapticFeedbackType.selectionClick'));
      // February has a 29th, so it can be picked without a year.
      await turnWheel(tester, 1, 28);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('February 29'), findsOneWidget);
    });

    testWidgets('S1.4 Android: the wheels keep their width as months change', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);
      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();
      final dialog = tester.getSize(find.byType(AlertDialog));

      await turnWheel(tester, 0, 8);

      expect(tester.getSize(find.byType(AlertDialog)), dialog);
    });

    testWidgets('S1.4 Android: with the year, Material\'s calendar', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);
      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();
      await pickMaterial(tester, monthsOn: 0, day: 3);

      await tester.tap(find.text('Include the year'));
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('S1.4 Android: the year opens on the date already picked', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);
      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();
      // 3 January is still ahead of today, 1 January 2027.
      await pickMaterial(tester, monthsOn: 0, day: 3);

      await tester.tap(find.text('Include the year'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<DatePickerDialog>(find.byType(DatePickerDialog))
            .initialDate,
        DateTime(2026, 1, 3),
      );
    });

    testWidgets('S1.4 Android: the year keeps 29 February', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();
      await pickMaterial(tester, monthsOn: 1, day: 29);

      await tester.tap(find.text('Include the year'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<DatePickerDialog>(find.byType(DatePickerDialog))
            .initialDate,
        DateTime(2024, 2, 29),
      );
    });

    testWidgets('S1.4 iOS: the year opens on the date already picked', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);
      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();
      final days = tester
          .widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
          .last;
      days.scrollController!.jumpTo(days.itemExtent * 2);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.textContaining('January 3'), findsWidgets);

      await tester.tap(find.byType(CupertinoSwitch).hitTestable().first);
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
            .initialDateTime,
        DateTime(2026, 1, 3),
      );
    });

    testWidgets('S1.4 Android: a shorter month keeps the day in it', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);
      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();

      await turnWheel(tester, 1, 30);
      await turnWheel(tester, 0, 3);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('April 30'), findsOneWidget);
    });

    testWidgets('S1.4 iOS uses wheels: month and day, or a date with a year', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);

      await tester.tap(find.text('Add the date'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoPicker), findsNWidgets(2));
      expect(find.byType(CupertinoDatePicker), findsNothing);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(CupertinoSwitch).hitTestable().first);
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoDatePicker), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      // D89: on iOS the date is a row in its group, its value trailing.
      expect(
        find.descendant(
          of: find.byType(CupertinoListTile),
          matching: find.textContaining('2027'),
        ),
        findsOneWidget,
      );
    });
  });

  group('story 3', () {
    testWidgets('S3.1 editing the date moves the card to its new place', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      expect(dotsLabel(tester), 'Card 1 of 2');

      await editFront(tester, 'Pat');
      expect(find.text('Edit card'), findsOneWidget);
      expect(tester.widget<TextField>(nameField).controller!.text, 'Pat');
      await tester.tap(find.text('January 5'));
      await tester.pumpAndSettle();
      await pickMaterial(tester, monthsOn: 1, day: 20);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(library.occasions['pat']!.month, 2);
      expect(dotsLabel(tester), 'Card 2 of 2');
      expect(cardLabelled('Pat,'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('Edit in the detail opens the editor', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byType(PageView));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();

      expect(find.byType(CardEditorScreen), findsOneWidget);
      expect(find.text('Edit card'), findsOneWidget);
    });

    testWidgets('S3.2 Delete in the editor asks, deletes and leaves', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await editFront(tester, 'Pat');

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text("Delete Pat's birthday?"), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(library.occasions.containsKey('pat'), isFalse);
      expect(find.byType(CardEditorScreen), findsNothing);
      expect(dotsLabel(tester), 'Card 1 of 1');
      expect(find.text('Card deleted'), findsNothing);
      semantics.dispose();
    });
  });

  group('FR-013 roomier rows and bar containers (D97)', () {
    /// The drawn circle; its tap target pads it out to 48.
    Size? buttonOf(WidgetTester tester, IconData icon) => tester
        .widget<IconButton>(
          find.ancestor(
            of: inEditor(find.byIcon(icon)),
            matching: find.byType(IconButton),
          ),
        )
        .style!
        .fixedSize!
        .resolve({});

    testWidgets('iOS: ✕ and ✓ are 44pt circles with 20pt symbols', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);

      expect(buttonOf(tester, CupertinoIcons.xmark), const Size(44, 44));
      expect(buttonOf(tester, CupertinoIcons.checkmark), const Size(44, 44));
      final close = tester.widget<IconButton>(
        find.ancestor(
          of: inEditor(find.byIcon(CupertinoIcons.xmark)),
          matching: find.byType(IconButton),
        ),
      );
      expect(close.style!.backgroundColor!.resolve({}), isNotNull);
      expect(
        tester.widget<Icon>(inEditor(find.byIcon(CupertinoIcons.xmark))).size,
        20,
      );
    });

    testWidgets('Android: a tonal close button and a filled Save', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);

      expect(buttonOf(tester, Icons.close), const Size(44, 44));
      expect(inEditor(find.byType(FilledButton)), findsOneWidget);
    });

    for (final (platform, name, label, gift) in [
      (
        TargetPlatform.iOS,
        CupertinoIcons.person,
        CupertinoIcons.tag,
        CupertinoIcons.gift,
      ),
      (
        TargetPlatform.android,
        Icons.person_outline,
        Icons.label_outline,
        Icons.card_giftcard_outlined,
      ),
    ]) {
      testWidgets('${platform.name}: text fields carry icons and line up', (
        tester,
      ) async {
        await pumpApp(tester, platform: platform);
        await openNew(tester);
        await chooseKind(tester, 'Other');

        expect(inEditor(find.byIcon(name)), findsOneWidget);
        expect(inEditor(find.byIcon(label)), findsOneWidget);
        expect(tester.widget<Icon>(inEditor(find.byIcon(gift))).size, 20);
        expect(
          tester.getTopLeft(inEditor(find.byType(EditableText).first)).dx,
          moreOrLessEquals(
            tester.getTopLeft(inEditor(find.text('Occasion'))).dx,
            epsilon: 1,
          ),
        );
      });
    }

    testWidgets('iOS: the ⌃⌄ is secondary and small, its menu hangs from it', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);

      final chevron = inEditor(
        find.byIcon(CupertinoIcons.chevron_up_chevron_down),
      );
      final icon = tester.widget<Icon>(chevron);
      expect(icon.size, AppSizes.rowAccessory);
      expect(
        icon.color,
        isSameColorAs(
          CupertinoColors.secondaryLabel.resolveFrom(tester.element(chevron)),
        ),
      );

      await tapInEditor(tester, find.byType(KindField));
      final menu = find.byType(CupertinoMenuItem).last;
      // Its trailing edge lines up with the ⌃⌄, as a pop-up button's menu.
      expect(
        tester.getTopRight(menu).dx,
        closeTo(tester.getTopRight(chevron).dx, 12),
      );
    });

    testWidgets('iOS: rows are at least 52pt and groups 24pt apart', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);

      final occasion = find.ancestor(
        of: inEditor(find.text('Occasion')),
        matching: find.byType(CupertinoListTile),
      );
      expect(tester.getSize(occasion).height, greaterThanOrEqualTo(52));
      final groups = inEditor(find.byType(FieldGroup));
      expect(
        tester.getTopLeft(groups.at(1)).dy -
            tester.getBottomLeft(groups.at(0)).dy,
        moreOrLessEquals(24, epsilon: 0.5),
      );
    });
  });

  group('FR-012 bar buttons (D96)', () {
    testWidgets('iOS: ✕ Cancel and a prominent ✓ Save, dimmed until ready', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);

      expect(inEditor(find.text('Cancel')), findsNothing);
      expect(inEditor(find.text('Save')), findsNothing);
      expect(inEditor(find.byIcon(CupertinoIcons.xmark)), findsOneWidget);
      final check = inEditor(find.byIcon(CupertinoIcons.checkmark));
      expect(
        find.ancestor(of: check, matching: find.byType(IconButton)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Opacity>(
              find.ancestor(of: check, matching: find.byType(Opacity)).first,
            )
            .opacity,
        AppColors.dimmedAlpha,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Save')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      expect(find.bySemanticsLabel('Cancel'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('Android: a close icon and the word Save', (tester) async {
      await pumpApp(tester);
      await openNew(tester);

      expect(inEditor(find.byTooltip('Cancel')), findsOneWidget);
      expect(inEditor(find.byIcon(Icons.close)), findsOneWidget);
      expect(
        inEditor(find.widgetWithText(FilledButton, 'Save')),
        findsOneWidget,
      );
    });
  });

  group('FR-011 rows like Reminders (D95)', () {
    InputDecoration decorationOf(WidgetTester tester, String text) => tester
        .widget<TextField>(
          find.ancestor(
            of: inEditor(find.text(text)),
            matching: find.byType(TextField),
          ),
        )
        .decoration!;

    Finder groupOf(String text) => find
        .ancestor(
          of: inEditor(find.text(text)),
          matching: find.byType(FieldGroup),
        )
        .first;

    testWidgets('iOS: a text field shows its name as a placeholder', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);

      final name = decorationOf(tester, 'Name');
      expect(name.labelText, isNull);
      expect(name.hintText, 'Name');
      await chooseKind(tester, 'Other');
      expect(decorationOf(tester, 'Name of the occasion').labelText, isNull);
    });

    testWidgets('Android: a text field keeps its floating label', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);

      expect(decorationOf(tester, 'Name').labelText, 'Name');
    });

    for (final (platform, icons) in [
      (
        TargetPlatform.iOS,
        [
          CupertinoIcons.gift,
          CupertinoIcons.calendar,
          CupertinoIcons.number,
          CupertinoIcons.bell,
          CupertinoIcons.paintbrush,
          CupertinoIcons.person_3,
        ],
      ),
      (
        TargetPlatform.android,
        [
          Icons.card_giftcard_outlined,
          Icons.calendar_today_outlined,
          Icons.tag,
          Icons.notifications_none_outlined,
          Icons.palette_outlined,
          Icons.group_outlined,
        ],
      ),
    ]) {
      testWidgets('${platform.name}: each non-text row leads with an icon', (
        tester,
      ) async {
        library.circles['family'] = aCircle(id: 'family', name: 'Family');
        await pumpApp(tester, platform: platform);
        await openNew(tester);

        for (final icon in icons) {
          expect(inEditor(find.byIcon(icon)), findsOneWidget, reason: '$icon');
        }
      });
    }

    testWidgets('the day-before reminder sits with the date', (tester) async {
      await pumpApp(tester);
      await openNew(tester);

      expect(
        tester.widget(groupOf('Remind me the day before')),
        same(tester.widget(groupOf('Include the year'))),
      );
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('${platform.name}: Delete is centred with no icon', (
        tester,
      ) async {
        await pumpApp(tester, platform: platform);
        await editFront(tester, 'Pat');
        await tester.ensureVisible(inEditor(find.text('Delete')));
        await tester.pumpAndSettle();

        final group = groupOf('Delete');
        expect(
          tester.getCenter(inEditor(find.text('Delete'))).dx,
          moreOrLessEquals(tester.getCenter(group).dx, epsilon: 1),
        );
        expect(
          tester.getSize(inEditor(find.text('Delete'))).width,
          lessThan(tester.getSize(group).width / 2),
        );
        expect(
          find.descendant(of: group, matching: find.byType(Icon)),
          findsNothing,
        );
      });
    }

    testWidgets('no circle row until a circle exists', (tester) async {
      await pumpApp(tester);
      await openNew(tester);

      expect(inEditor(find.byType(CirclesField)), findsNothing);
    });
  });

  group('FR-009 form colours and text levels (D92)', () {
    Color labelColour(WidgetTester tester) => tester
        .widget<TextField>(
          find.ancestor(
            of: inEditor(find.text('Name')),
            matching: find.byType(TextField),
          ),
        )
        .decoration!
        .labelStyle!
        .color!;

    Color colourLabel(WidgetTester tester) =>
        tester.widget<Text>(inEditor(find.text('Colour'))).style!.color!;

    Color sheet(WidgetTester tester) => tester
        .widget<Scaffold>(
          find.ancestor(
            of: find.byType(FieldGroup).first,
            matching: find.byType(Scaffold),
          ),
        )
        .backgroundColor!;

    testWidgets('iOS dark: an elevated sheet with lighter groups', (
      tester,
    ) async {
      await pumpApp(
        tester,
        platform: TargetPlatform.iOS,
        brightness: Brightness.dark,
      );
      await openNew(tester);

      expect(sheet(tester), isSameColorAs(const Color(0xFF1C1C1E)));
      final row = tester.element(inEditor(find.text('Occasion')));
      expect(
        CupertinoColors.secondarySystemGroupedBackground.resolveFrom(row),
        isSameColorAs(const Color(0xFF2C2C2E)),
      );
      final secondary = CupertinoColors.secondaryLabel.resolveFrom(row);
      expect(labelColour(tester), isSameColorAs(secondary));
      expect(colourLabel(tester), isSameColorAs(secondary));
    });

    testWidgets('iOS light: grouped background behind white groups', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);

      expect(sheet(tester), isSameColorAs(const Color(0xFFF2F2F7)));
      expect(
        CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          tester.element(inEditor(find.text('Occasion'))),
        ),
        isSameColorAs(const Color(0xFFFFFFFF)),
      );
    });

    testWidgets('Android dark: the same structure in neutral tones', (
      tester,
    ) async {
      await pumpApp(tester, brightness: Brightness.dark);
      await openNew(tester);

      expect(sheet(tester), AppColors.formSheetDark);
      final group = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(FieldGroup).first,
              matching: find.byType(Material),
            )
            .first,
      );
      expect(group.color, AppColors.formGroupDark);
      expect(labelColour(tester), AppColors.secondaryDark);
      expect(colourLabel(tester), AppColors.secondaryDark);
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('${platform.name}: no field has a full-strength stroke', (
        tester,
      ) async {
        await pumpApp(tester, platform: platform);
        await openNew(tester);

        expect(inEditor(find.byType(OutlinedButton)), findsNothing);
        for (final field in tester.widgetList<TextField>(
          inEditor(find.byType(TextField)),
        )) {
          expect(field.decoration!.border, InputBorder.none);
        }
        final date = find.ancestor(
          of: inEditor(find.text('Add the date')),
          matching: find.byType(
            platform == TargetPlatform.iOS ? CupertinoListTile : ListTile,
          ),
        );
        expect(date, findsOneWidget);
      });
    }
  });

  group('D89 native choices', () {
    testWidgets('FR-007 iOS: the occasion is a pop-up row in a group', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);

      final row = find.ancestor(
        of: inEditor(find.text('Occasion')),
        matching: find.byType(CupertinoListTile),
      );
      expect(row, findsOneWidget);
      expect(
        find.ancestor(of: row, matching: find.byType(CupertinoListSection)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Birthday')),
        findsOneWidget,
      );

      await tapInEditor(tester, row);
      final items = find.byType(CupertinoMenuItem);
      expect(items, findsNWidgets(4));
      final checked = tester
          .widgetList<CupertinoMenuItem>(items)
          .where((item) => item.leading != null)
          .map((item) => (item.child as Text).data);
      expect(checked, ['Birthday']);

      await tester.tap(find.text('In memory').last);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: row, matching: find.text('In memory')),
        findsOneWidget,
      );
    });

    testWidgets('FR-007 Android: the occasion is a menu row in a group', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);

      final row = find.ancestor(
        of: inEditor(find.text('Occasion')),
        matching: find.byType(ListTile),
      );
      expect(row, findsOneWidget);
      expect(
        find.ancestor(of: row, matching: find.byType(FieldGroup)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Birthday')),
        findsOneWidget,
      );

      await tapInEditor(tester, row);
      final items = find.byType(MenuItemButton);
      expect(items, findsNWidgets(4));
      final checked = tester
          .widgetList<MenuItemButton>(items)
          .where((item) => item.leadingIcon != null)
          .map((item) => (item.child! as Text).data);
      expect(checked, ['Birthday']);

      await tester.tap(find.text('In memory').last);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: row, matching: find.text('In memory')),
        findsOneWidget,
      );
    });

    testWidgets('FR-008 iOS: Discard confirms with an action sheet', (
      tester,
    ) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);
      await tester.enterText(nameField, 'Sam');
      await tester.pump();

      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      expect(find.byType(CupertinoActionSheet), findsOneWidget);
      expect(
        tester
            .widget<CupertinoActionSheetAction>(
              find.widgetWithText(CupertinoActionSheetAction, 'Discard'),
            )
            .isDestructiveAction,
        isTrue,
      );
    });
  });

  group('story 2', () {
    setUp(() => addCard('leah', 'Leah', month: 6, day: 1));

    testWidgets('S2.1 the With field suggests no names (D129)', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Sam K');
      await chooseKind(tester, 'Anniversary');
      final shown = find.text('Leah').evaluate().length;

      await tester.enterText(find.widgetWithText(TextField, 'With'), 'Le');
      await tester.pumpAndSettle();

      expect(find.text('Leah'), findsNWidgets(shown));
      expect(find.text('Choose or type a name'), findsNothing);
    });

    testWidgets('S2.2 an anniversary for two is one card', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Sam K');
      await chooseKind(tester, 'Anniversary');

      await tester.enterText(find.widgetWithText(TextField, 'With'), 'Leah');
      await tester.pumpAndSettle();
      await save(tester);

      final occasion = library.occasions.values.singleWhere(
        (o) => o.kind == OccasionKind.anniversary,
      );
      final ids = library.occasionPeople[occasion.id]!;
      expect(ids, hasLength(2));
      expect(library.people[ids.first]!.name, 'Sam K');
      expect(library.people[ids.last]!.name, 'Leah');
      expect(cardLabelled('Sam K & Leah,'), findsOneWidget);
    });

    testWidgets('S2.1 a typed second person is a new person', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Sam K');
      await chooseKind(tester, 'Anniversary');
      expect(find.text('Save'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'With'), 'Jo');
      await tester.pumpAndSettle();
      await save(tester);

      final names = library.people.values.map((p) => p.name);
      expect(names, containsAll(['Sam K', 'Jo']));
    });

    testWidgets('S2.3 In memory shows no age and turns the nudge off', (
      tester,
    ) async {
      library.occasions['pat'] = library.occasions['pat']!.copyWith(year: 1940);
      await pumpApp(tester);
      await editFront(tester, 'Pat');
      await tapInEditor(tester, find.text('Remind me the day before'));
      expect(inEditor(find.textContaining('Turns')), findsOneWidget);

      await chooseKind(tester, 'In memory');

      expect(inEditor(find.textContaining('Turns')), findsNothing);
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Remind me the day before'),
            )
            .value,
        isFalse,
      );
    });

    testWidgets('an Other date saves only once it has a label', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Mum');
      await chooseKind(tester, 'Other');
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
        isNull,
      );

      await tester.enterText(
        find.widgetWithText(TextField, 'Name of the occasion'),
        'Name day',
      );
      await tester.pump();
      await save(tester);

      expect(
        library.occasions.values.map((o) => o.label),
        contains('Name day'),
      );
    });
  });

  group('story 5', () {
    testWidgets('S5.2 the day-before switch is saved on the person', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Mum');

      await tapInEditor(tester, find.text('Remind me the day before'));
      await save(tester);

      final mum = library.people.values.singleWhere((p) => p.name == 'Mum');
      expect(mum.remindDayBefore, isFalse);
    });

    testWidgets('S5.3 a swatch changes the card colour live', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      Color fill() =>
          tester.widget<CardSurface>(inEditor(find.byType(CardSurface))).fill;
      expect(fill(), isNot(CardPalette.sky.fill(Brightness.light)));

      await tapInEditor(tester, find.bySemanticsLabel('Sky'));

      expect(fill(), CardPalette.sky.fill(Brightness.light));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Sky')),
        isSemantics(isSelected: true, isButton: true),
      );
    });

    testWidgets('S5.1 a chosen photo shows on the card and is saved', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);
      photos.next = 'mum.jpg';

      await choosePhotoInSheet(tester);

      expect(
        tester.widget<FaceSphere>(inEditor(find.byType(FaceSphere))).photo,
        '/photos/mum.jpg',
      );
      expect(find.bySemanticsLabel('Change photo'), findsOneWidget);
      await nameAndDate(tester, 'Mum');
      await save(tester);

      final mum = library.people.values.singleWhere((p) => p.name == 'Mum');
      expect(mum.photoPath, 'mum.jpg');
      expect(photos.deleted, isEmpty);
    });

    testWidgets('discarding removes the picked photo', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      photos.next = 'mum.jpg';
      await choosePhotoInSheet(tester);

      await tester.tap(cancelButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(photos.deleted, ['mum.jpg']);
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('S5.4 a photo can be removed (${platform.name})', (
        tester,
      ) async {
        library.people['Pat'] = library.people['Pat']!.copyWith(
          photoPath: 'pat.jpg',
        );
        final semantics = tester.ensureSemantics();
        await pumpApp(tester, platform: platform);
        await editFront(tester, 'Pat');

        await tapInEditor(tester, find.bySemanticsLabel('Change photo'));
        expect(find.text('Choose another photo'), findsOneWidget);
        await tester.tap(find.text('Remove photo'));
        await tester.pumpAndSettle();

        expect(
          tester.widget<FaceSphere>(inEditor(find.byType(FaceSphere))).photo,
          isNull,
        );
        expect(
          find.bySemanticsLabel('Choose a photo or animal'),
          findsOneWidget,
        );
        expect(photos.deleted, isEmpty);
        await save(tester);

        expect(library.people['Pat']!.photoPath, isNull);
        expect(photos.deleted, ['pat.jpg']);
        semantics.dispose();
      });
    }

    testWidgets('S5.4 Cancel keeps the photo', (tester) async {
      library.people['Pat'] = library.people['Pat']!.copyWith(
        photoPath: 'pat.jpg',
      );
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await editFront(tester, 'Pat');

      await tapInEditor(tester, find.bySemanticsLabel('Change photo'));
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      expect(
        tester.widget<FaceSphere>(inEditor(find.byType(FaceSphere))).photo,
        '/photos/pat.jpg',
      );
      semantics.dispose();
    });

    testWidgets('S5.4 Choose another photo replaces it', (tester) async {
      library.people['Pat'] = library.people['Pat']!.copyWith(
        photoPath: 'pat.jpg',
      );
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await editFront(tester, 'Pat');
      photos.next = 'new.jpg';

      await tapInEditor(tester, find.bySemanticsLabel('Change photo'));
      await tester.tap(find.text('Choose another photo'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<FaceSphere>(inEditor(find.byType(FaceSphere))).photo,
        '/photos/new.jpg',
      );
      semantics.dispose();
    });

    testWidgets("S18.1.1 an anniversary's sphere chooses the couple's photo", (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Sam K');
      await chooseKind(tester, 'Anniversary');
      await tester.enterText(find.widgetWithText(TextField, 'With'), 'Leah');
      await tester.pumpAndSettle();
      photos.next = 'us.jpg';

      await choosePhotoInSheet(tester);

      expect(
        tester.widget<FaceSphere>(inEditor(find.byType(FaceSphere))).photo,
        '/photos/us.jpg',
      );
      await save(tester);

      final occasion = library.occasions.values.singleWhere(
        (o) => o.kind == OccasionKind.anniversary,
      );
      expect(occasion.photoPath, 'us.jpg');
      final sam = library.people.values.singleWhere((p) => p.name == 'Sam K');
      expect(sam.photoPath, isNull);
    });

    group('spec 020 animal faces', () {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        testWidgets('S20.1.1 a birthday offers a photo or an animal '
            '(${platform.name})', (tester) async {
          await pumpApp(tester, platform: platform);
          await openNew(tester);

          await tapInEditor(
            tester,
            find.bySemanticsLabel('Choose a photo or animal'),
          );

          expect(find.text('Choose a photo'), findsOneWidget);
          expect(find.text('Choose an animal'), findsOneWidget);
          expect(find.text('Cancel'), findsWidgets);
          expect(find.text('Remove photo'), findsNothing);
        });
      }

      testWidgets('S20.1.3 a tapped animal shows on the card and is saved', (
        tester,
      ) async {
        await pumpApp(tester);
        await openNew(tester);
        await openAnimals(tester);
        haptics.clear();

        expect(find.text('Choose an animal'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Panda'));
        await tester.pumpAndSettle();

        expect(find.byType(AnimalSheet), findsNothing);
        expect(haptics, ['HapticFeedbackType.selectionClick']);
        expect(photos.faces, [AnimalFace.panda]);
        expect(editorPhoto(tester), '/photos/panda-1.jpg');
        expect(find.bySemanticsLabel('Change photo'), findsOneWidget);
        await nameAndDate(tester, 'Mum');
        await save(tester);

        final mum = library.people.values.singleWhere((p) => p.name == 'Mum');
        expect(mum.photoPath, 'panda-1.jpg');
      });

      testWidgets('S20.1.4 with a picture the sheet also offers Remove', (
        tester,
      ) async {
        library.people['Pat'] = library.people['Pat']!.copyWith(
          photoPath: 'pat.jpg',
        );
        await pumpApp(tester);
        await editFront(tester, 'Pat');

        await tapInEditor(tester, find.bySemanticsLabel('Change photo'));

        expect(find.text('Choose another photo'), findsOneWidget);
        expect(find.text('Choose an animal'), findsOneWidget);
        expect(find.text('Remove photo'), findsOneWidget);
        await tester.tap(find.text('Choose an animal'));
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel('Koala'));
        await tester.pumpAndSettle();
        await save(tester);

        expect(library.people['Pat']!.photoPath, 'koala-1.jpg');
        expect(photos.deleted, ['pat.jpg']);
      });

      testWidgets('S20.1.5 cancelling the editor discards the animal', (
        tester,
      ) async {
        await pumpApp(tester);
        await openNew(tester);
        await openAnimals(tester);
        await tester.tap(find.bySemanticsLabel('Panda'));
        await tester.pumpAndSettle();

        await tester.tap(cancelButton);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();

        expect(photos.deleted, ['panda-1.jpg']);
      });

      testWidgets('S20.1.7 closing the animal sheet changes nothing', (
        tester,
      ) async {
        await pumpApp(tester);
        await openNew(tester);
        await openAnimals(tester);

        await tester.tap(
          find.descendant(
            of: find.byType(AnimalSheet),
            matching: find.byType(BarCloseButton),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AnimalSheet), findsNothing);
        expect(photos.faces, isEmpty);
        expect(editorPhoto(tester), isNull);
      });

      testWidgets('S20.1.6 an In memory card opens the picker directly', (
        tester,
      ) async {
        await pumpApp(tester);
        await openNew(tester);
        await chooseKind(tester, 'In memory');
        photos.next = 'nana.jpg';

        await tapInEditor(tester, find.bySemanticsLabel('Choose a photo'));

        expect(find.text('Choose an animal'), findsNothing);
        expect(editorPhoto(tester), '/photos/nana.jpg');
      });

      testWidgets('S20.4 the couple face comes first on an anniversary only', (
        tester,
      ) async {
        await pumpApp(tester);
        await openNew(tester);
        await openAnimals(tester);
        expect(
          tester.widget<AnimalSheet>(find.byType(AnimalSheet)).faces,
          AnimalFace.offeredFor(OccasionKind.birthday),
        );
        expect(find.bySemanticsLabel('Bear and cat'), findsNothing);
        await tester.tap(
          find.descendant(
            of: find.byType(AnimalSheet),
            matching: find.byType(BarCloseButton),
          ),
        );
        await tester.pumpAndSettle();

        await nameAndDate(tester, 'Sam K');
        await chooseKind(tester, 'Anniversary');
        await openAnimals(tester);

        final faces = tester
            .widget<AnimalSheet>(find.byType(AnimalSheet))
            .faces;
        expect(faces.first, AnimalFace.couple);
        expect(faces, hasLength(21));
        expect(find.bySemanticsLabel('Bear and cat'), findsOneWidget);
      });

      testWidgets('a face that could not be stored says so', (tester) async {
        photos.faceError = StateError('no space');
        await pumpApp(tester);
        await openNew(tester);
        await openAnimals(tester);

        await tester.tap(find.bySemanticsLabel('Panda'));
        await tester.pumpAndSettle();

        expect(
          find.text("Couldn't add the photo. Try another one."),
          findsOneWidget,
        );
        expect(editorPhoto(tester), isNull);
      });
    });

    testWidgets('a new card can join an existing circle', (tester) async {
      library.circles['family'] = aCircle(id: 'family', name: 'Family');
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Mum');

      await tapInEditor(tester, inEditor(find.text('None')));
      await tester.tap(find.text('Family').last);
      await tester.pumpAndSettle();
      // The menu stays open for more ticks; a tap outside closes it.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await save(tester);

      final mum = library.people.values.singleWhere((p) => p.name == 'Mum');
      expect(library.circleMembers['family'], [mum.id]);
    });

    testWidgets('D111 editing ticks and unticks circles', (tester) async {
      library
        ..circles['family'] = aCircle(id: 'family', name: 'Family')
        ..circles['work'] = aCircle(id: 'work', name: 'Work', position: 1)
        ..circleMembers['family'] = ['Pat'];
      await pumpApp(tester);
      await editFront(tester, 'Pat');

      final row = inEditor(find.text('Family')).last;
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tapInEditor(tester, row);
      await tester.tap(find.text('Family').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Work').last);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await save(tester);

      expect(library.circleMembers['family'], isEmpty);
      expect(library.circleMembers['work'], ['Pat']);
    });
  });

  group('story 4', () {
    setUp(() => notifications.allowed = false);

    testWidgets('S4.1 a saved card is followed by the explanation; Turn on '
        'asks', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Mum');
      await save(tester);

      expect(
        find.text('Get one quiet note a week before each month starts'),
        findsOneWidget,
      );
      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();

      expect(notifications.permissionRequests, 1);
      expect(find.text('Turn on'), findsNothing);
    });

    testWidgets('A34 the explanation offers the day-before nudge, on; kept '
        'on, the first card and new ones have it', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Mum');
      await save(tester);

      final offer = find.widgetWithText(
        SwitchListTile,
        'Also remind me the day before each date',
      );
      expect(tester.widget<SwitchListTile>(offer).value, isTrue);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      final mum = library.people.values.firstWhere((p) => p.name == 'Mum');
      expect(mum.remindDayBefore, isTrue);
      await openNew(tester);
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Remind me the day before'),
            )
            .value,
        isTrue,
      );
    });

    testWidgets('A34 turned off in the explanation, new cards start without '
        'the nudge', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Mum');
      await save(tester);
      await tester.tap(find.text('Also remind me the day before each date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      final mum = library.people.values.firstWhere((p) => p.name == 'Mum');
      expect(mum.remindDayBefore, isFalse);
      await openNew(tester);
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Remind me the day before'),
            )
            .value,
        isFalse,
      );
    });

    testWidgets('S4.3 after Not now it never shows again', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Mum');
      await save(tester);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      await openNew(tester);
      await nameAndDate(tester, 'Dad');
      await save(tester);

      expect(find.text('Not now'), findsNothing);
      expect(notifications.permissionRequests, 0);
    });

    testWidgets('an edit is not followed by the explanation', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await editFront(tester, 'Pat');
      await tester.enterText(nameField, 'Patricia');
      await save(tester);

      expect(find.text('Turn on'), findsNothing);
      semantics.dispose();
    });

    testWidgets('meets the accessibility guidelines at 200% text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await openNew(tester);
      await nameAndDate(tester, 'Mum');
      await save(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Turn on'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  });

  group('D87 names wrap between words', () {
    for (final (size, scale) in [
      (const Size(390, 844), 1.0),
      (const Size(320, 568), 1.0),
      (const Size(320, 568), 2.0),
    ]) {
      for (final name in ['Gjgugjgjjghj', 'Bartholomew Featherstonehaugh']) {
        testWidgets('"$name" at ${size.width.toInt()} wide, ${scale}x', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          library.people['Pat'] = library.people['Pat']!.copyWith(name: name);
          await pumpApp(tester, size: size, textScale: scale);
          await editFront(tester, name);

          double sizeOf(String text) => tester
              .widget<Text>(
                find.descendant(
                  of: find.byType(EditorHeader),
                  matching: find.text(text),
                ),
              )
              .style!
              .fontSize!;
          final floor =
              AppTypography.cardName.fontSize! * AppSizes.nameMinScale;
          expect(sizeOf(name), greaterThanOrEqualTo(floor));
          // Only a word still too wide at 75% wraps inside itself.
          if (sizeOf(name) > floor) {
            expect(
              linesOf(tester, name).first,
              lessThanOrEqualTo(name.split(' ').length),
            );
          }
          expect(linesOf(tester, 'Birthday'), everyElement(1));
          expect(sizeOf('Birthday'), lessThanOrEqualTo(sizeOf(name)));
          expect(tester.takeException(), isNull);
          semantics.dispose();
        });
      }
    }

    testWidgets('FR-006 a 100-character name keeps the card in proportion', (
      tester,
    ) async {
      const name =
          'Maria Fernanda Isabel Cristina de los Angeles Gutierrez Montenegro '
          'y Valdes Arrieta Sotomayor Bellas';
      expect(name.length, Person.maxNameLength);
      library.people['Pat'] = library.people['Pat']!.copyWith(name: name);
      await pumpApp(tester, size: const Size(390, 844));
      await editFront(tester, name);

      final card = tester.getSize(find.byType(EditorHeader));
      // The photo gives up its room first; the card grows only by what two
      // lines beside the smallest photo need.
      expect(card.height, lessThan(card.width));
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(EditorHeader),
                matching: find.byType(FaceSphere),
              ),
            )
            .width,
        AppSizes.editorSphereMin,
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(EditorHeader),
          matching: find.text(name),
        ),
      );
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .controller
            .text,
        name,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('D84 top bar', () {
    testWidgets('Cancel, title and Save share one line when they fit', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(600, 900));
      await openNew(tester);

      final title = tester.getCenter(find.text('New card'));
      expect(tester.getCenter(cancelButton).dy, closeTo(title.dy, 1));
      expect(tester.getCenter(find.text('Save')).dy, closeTo(title.dy, 1));
    });

    testWidgets('the title drops under the buttons when they don\'t', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(320, 568), textScale: 2);
      await openNew(tester);

      expect(
        tester.getTopLeft(find.text('New card')).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(cancelButton).dy),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('D84 the card stays the hero', () {
    testWidgets('the countdown sits top left once there is a date', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, size: const Size(390, 844));
      await editFront(tester, 'Pat');

      final header = find.byType(EditorHeader);
      final countdown = find.descendant(
        of: header,
        matching: find.text('In 4 days'),
      );
      expect(countdown, findsOneWidget);
      final sphere = find.descendant(
        of: header,
        matching: find.byType(FaceSphere),
      );
      expect(
        tester.getBottomLeft(countdown).dy,
        lessThanOrEqualTo(tester.getTopLeft(sphere).dy),
      );
      expect(
        tester.getTopLeft(countdown).dx,
        lessThan(tester.getTopLeft(sphere).dx),
      );
      semantics.dispose();
    });

    testWidgets('the circle sits top right, as on the card', (tester) async {
      library
        ..circles['family'] = aCircle(id: 'family')
        ..circleMembers['family'] = ['Pat'];
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, size: const Size(390, 844));
      await editFront(tester, 'Pat');

      final header = find.byType(EditorHeader);
      final circle = find.descendant(of: header, matching: find.text('Family'));
      final countdown = find.descendant(
        of: header,
        matching: find.text('In 4 days'),
      );
      expect(circle, findsOneWidget);
      expect(
        tester.getCenter(circle).dy,
        closeTo(tester.getCenter(countdown).dy, 1),
      );
      expect(
        tester.getTopLeft(circle).dx,
        greaterThan(tester.getTopRight(countdown).dx),
      );
      semantics.dispose();
    });

    testWidgets('a new card shows the circle it is being added to', (
      tester,
    ) async {
      library.circles['family'] = aCircle(id: 'family');
      final container = await pumpApp(tester);
      unawaited(
        container.read(routerProvider).push(Routes.newCard(circleId: 'family')),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(EditorHeader),
          matching: find.text('Family'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a new card has no countdown until it has a date', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);

      expect(
        find.descendant(
          of: find.byType(EditorHeader),
          matching: find.textContaining(RegExp('^In |Today|Tomorrow')),
        ),
        findsNothing,
      );
    });

    testWidgets(
      'at least three quarters of its width tall, name field on screen',
      (tester) async {
        await pumpApp(tester, size: const Size(390, 844));
        await openNew(tester);

        final card = tester.getSize(find.byType(EditorHeader));
        expect(card.height, greaterThanOrEqualTo(card.width * 0.75 - 0.5));
        expect(tester.getBottomLeft(nameField).dy, lessThan(844));
      },
    );

    testWidgets('side by side when the window is short', (tester) async {
      await pumpApp(tester, size: const Size(844, 390));
      await openNew(tester);

      final header = find.byType(EditorHeader);
      final sphere = find.descendant(
        of: header,
        matching: find.byType(FaceSphere),
      );
      final kind = find.descendant(of: header, matching: find.text('Birthday'));
      expect(
        tester.getTopRight(sphere).dx,
        lessThanOrEqualTo(tester.getTopLeft(kind).dx),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('FR-006 side by side, a long name stops at two lines', (
    tester,
  ) async {
    const name =
        'Maria Fernanda Isabel Cristina de los Angeles Gutierrez Montenegro '
        'y Valdes Arrieta Sotomayor Bellas';
    library.people['Pat'] = library.people['Pat']!.copyWith(name: name);
    await pumpApp(tester, size: const Size(844, 390));
    await editFront(tester, name);

    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.byType(EditorHeader), matching: find.text(name)),
    );
    expect(paragraph.maxLines, AppSizes.nameLines);
    expect(paragraph.didExceedMaxLines, isTrue);
    expect(tester.takeException(), isNull);
  });

  group('S1.5 names', () {
    testWidgets('take up to 100 characters as people read them', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNew(tester);

      await tester.enterText(nameField, 'a' * 120);
      await tester.pump();
      expect(tester.widget<TextField>(nameField).controller!.text.length, 100);

      // One family emoji is several code points but one character.
      await tester.enterText(nameField, '👨‍👩‍👧' * 101);
      await tester.pump();
      expect(
        tester.widget<TextField>(nameField).controller!.text.characters.length,
        100,
      );
    });

    testWidgets('show a counter only in the last 10', (tester) async {
      await pumpApp(tester);
      await openNew(tester);

      await tester.enterText(nameField, 'a' * 89);
      await tester.pump();
      expect(find.text('89/100'), findsNothing);

      await tester.enterText(nameField, 'a' * 90);
      await tester.pump();
      expect(find.text('90/100'), findsOneWidget);
    });
  });

  group('leaving', () {
    testWidgets('Cancel with no changes closes at once', (tester) async {
      await pumpApp(tester);
      await openNew(tester);

      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      expect(find.byType(CardEditorScreen), findsNothing);
    });

    testWidgets('Cancel with changes asks to discard them', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await tester.enterText(nameField, 'Mum');
      await tester.pump();

      await tester.tap(cancelButton);
      await tester.pumpAndSettle();
      expect(find.text('Discard your changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.byType(CardEditorScreen), findsOneWidget);

      await tester.tap(cancelButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(CardEditorScreen), findsNothing);
      expect(library.people, hasLength(2));
    });
  });

  testWidgets('FR-001 a circle in the route pre-fills the circle', (
    tester,
  ) async {
    library.circles['family'] = aCircle(id: 'family');
    final container = await pumpApp(tester);

    unawaited(
      container.read(routerProvider).push(Routes.newCard(circleId: 'family')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(nameField, 'Mum');
    await tester.tap(find.text('Add the date'));
    await tester.pumpAndSettle();
    await pickMaterial(tester, monthsOn: 0, day: 3);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final mum = library.people.values.singleWhere((p) => p.name == 'Mum');
    expect(library.circleMembers['family'], [mum.id]);
  });

  testWidgets('the keyboard moves the content, not the layout', (tester) async {
    await pumpApp(tester, size: const Size(320, 568));
    await openNew(tester);
    final scaffold = tester.getSize(find.byType(Scaffold).last);
    final save = tester.getTopLeft(find.text('Save'));

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.tap(nameField);
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(Scaffold).last), scaffold);
    expect(tester.getTopLeft(find.text('Save')), save);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FR-004 meets the accessibility guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await editFront(tester, 'Pat');

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  testWidgets('FR-004 200% text fits 320 × 568', (tester) async {
    await pumpApp(tester, size: const Size(320, 568), textScale: 2);
    await editFront(tester, 'Pat');

    expect(tester.takeException(), isNull);
    expect(find.text('Edit card'), findsOneWidget);
  });

  group('D99 device check', () {
    testWidgets('Android: a switch gives the selection click', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      haptics.clear();

      await tester.tap(find.text('Remind me the day before'));
      await tester.pumpAndSettle();

      expect(haptics, ['HapticFeedbackType.selectionClick']);
    });

    testWidgets('a tap outside the field closes the keyboard', (tester) async {
      await pumpApp(tester, platform: TargetPlatform.iOS);
      await openNew(tester);
      await tester.showKeyboard(find.byType(TextField).first);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tapAt(tester.getCenter(find.text('New card')));
      await tester.pumpAndSettle();

      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('scrolling the form closes the keyboard', (tester) async {
      await pumpApp(tester);
      await openNew(tester);
      await tester.showKeyboard(find.byType(TextField).first);
      await tester.pumpAndSettle();

      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();

      expect(tester.testTextInput.isVisible, isFalse);
    });
  });
}
