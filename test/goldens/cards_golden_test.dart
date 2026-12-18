@Tags(['golden'])
library;

import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/closing_card.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/empty_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/harness.dart';

const mum = CardView(
  occasionId: 'mum',
  kind: OccasionKind.birthday,
  names: ['Mum Jones'],
  color: CardColor.peach,
  on: LocalDate(2026, 12, 10),
  daysAway: 3,
  circles: [
    CircleMark(id: 'family', name: 'Family', color: CardColor.sage),
    CircleMark(id: 'work', name: 'Work', color: CardColor.sky),
  ],
  count: 60,
);

Widget framed(Widget card) => Padding(
  padding: const EdgeInsets.all(28),
  child: SizedBox(width: 334, height: 557, child: card),
);

/// On the day itself, at rest (D127, D131).
final mumToday = mum.copyWith(daysAway: 0);
const wedding = CardView(
  occasionId: 'wedding',
  kind: OccasionKind.anniversary,
  names: ['Sam', 'Leah'],
  color: CardColor.sky,
  on: LocalDate(2026, 12, 10),
  daysAway: 0,
  circles: [CircleMark(id: 'friends', name: 'Friends', color: CardColor.rose)],
  count: 25,
);

void main() {
  for (final brightness in Brightness.values) {
    final name = brightness.name;
    testWidgets('DateCard birthday today $name', (tester) async {
      await pumpComponent(
        tester,
        framed(DateCard(card: mumToday)),
        brightness: brightness,
      );
      await expectLater(
        find.byType(DateCard),
        matchesGoldenFile('cards/date_card_birthday_today_$name.png'),
      );
    });

    testWidgets('DateCard anniversary today $name', (tester) async {
      await pumpComponent(
        tester,
        framed(const DateCard(card: wedding)),
        brightness: brightness,
      );
      await expectLater(
        find.byType(DateCard),
        matchesGoldenFile('cards/date_card_anniversary_today_$name.png'),
      );
    });
  }

  for (final MapEntry(key: name, value: variant) in goldenVariants.entries) {
    testWidgets('DateCard $name', (tester) async {
      await pumpComponent(
        tester,
        framed(const DateCard(card: mum)),
        brightness: variant.brightness,
        textScale: variant.textScale,
      );
      await expectLater(
        find.byType(DateCard),
        matchesGoldenFile('cards/date_card_$name.png'),
      );
    });

    testWidgets('EmptyCard $name', (tester) async {
      await pumpComponent(
        tester,
        framed(
          const EmptyCard(
            title: 'Keep the dates that matter',
            line: 'Add a birthday, an anniversary or a day to remember.',
            primaryLabel: 'Start with an empty card',
            secondaryLabel: 'Import',
          ),
        ),
        brightness: variant.brightness,
        textScale: variant.textScale,
      );
      await expectLater(
        find.byType(EmptyCard),
        matchesGoldenFile('cards/empty_card_$name.png'),
      );
    });

    testWidgets('ClosingCard $name', (tester) async {
      await pumpComponent(
        tester,
        framed(
          ClosingCard(
            title: "That's everyone for the next 12 months",
            line: '48 dates',
            backLabel: 'Back to today',
            onBack: () {},
          ),
        ),
        brightness: variant.brightness,
        textScale: variant.textScale,
      );
      await expectLater(
        find.byType(ClosingCard),
        matchesGoldenFile('cards/closing_card_$name.png'),
      );
    });
  }

  testWidgets('DateCard side by side', (tester) async {
    await pumpComponent(
      tester,
      const Padding(
        padding: EdgeInsets.all(28),
        child: SizedBox(
          width: 600,
          height: 300,
          child: DateCard(card: mum, sideBySide: true),
        ),
      ),
      size: const Size(700, 400),
    );
    await expectLater(
      find.byType(DateCard),
      matchesGoldenFile('cards/date_card_side_by_side.png'),
    );
  });
}
