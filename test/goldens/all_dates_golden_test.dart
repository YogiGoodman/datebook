@Tags(['golden'])
library;

import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/all_dates/view_models/all_dates_view_model.dart';
import 'package:datebook/ui/all_dates/widgets/all_dates_view.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/harness.dart';

CardView _card(
  String id,
  List<String> names,
  CardColor color,
  LocalDate on,
  int daysAway, {
  OccasionKind kind = OccasionKind.birthday,
  int? count,
}) => CardView(
  occasionId: id,
  kind: kind,
  names: names,
  color: color,
  on: on,
  daysAway: daysAway,
  circles: const [],
  count: count,
);

final _sections = groupByMonth([
  _card('a', ['Mum'], CardColor.peach, const LocalDate(2027, 1, 12), 0),
  _card(
    'b',
    ['Sam', 'Leah'],
    CardColor.sky,
    const LocalDate(2027, 1, 13),
    1,
    kind: OccasionKind.anniversary,
    count: 5,
  ),
  _card(
    'c',
    ['Grandad'],
    CardColor.sage,
    const LocalDate(2027, 1, 30),
    18,
    kind: OccasionKind.memorial,
  ),
  _card(
    'd',
    ['Priya'],
    CardColor.lilac,
    const LocalDate(2027, 2, 4),
    23,
    count: 34,
  ),
]);

void main() {
  for (final MapEntry(key: name, value: variant) in goldenVariants.entries) {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('AllDatesView ${platform.name} $name', (tester) async {
        await pumpComponent(
          tester,
          ProviderScope(
            overrides: [allDatesViewModelProvider.overrideWithValue(_sections)],
            child: const Scaffold(body: SafeArea(child: AllDatesView())),
          ),
          size: const Size(390, 700),
          brightness: variant.brightness,
          textScale: variant.textScale,
          platform: platform,
        );
        await expectLater(
          find.byType(AllDatesView),
          matchesGoldenFile('all_dates/${platform.name}_$name.png'),
        );
      });
    }
  }
}
