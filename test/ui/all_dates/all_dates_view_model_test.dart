import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/all_dates/view_models/all_dates_view_model.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_test/flutter_test.dart';

CardView _card(String name, LocalDate on) => CardView(
  occasionId: name,
  kind: OccasionKind.birthday,
  names: [name],
  color: CardColor.sky,
  on: on,
  daysAway: 0,
  circles: const [],
);

void main() {
  test('S1.2 dates group by month, soonest first', () {
    final sections = groupByMonth([
      _card('Ann', const LocalDate(2026, 12, 20)),
      _card('Ben', const LocalDate(2027, 1, 3)),
      _card('Cal', const LocalDate(2027, 1, 30)),
      _card('Dee', const LocalDate(2027, 12, 1)),
    ]);
    expect(
      [for (final s in sections) s.month],
      const [
        LocalDate(2026, 12, 1),
        LocalDate(2027, 1, 1),
        LocalDate(2027, 12, 1),
      ],
    );
    expect(
      [
        for (final s in sections) [for (final c in s.cards) c.occasionId],
      ],
      [
        ['Ann'],
        ['Ben', 'Cal'],
        ['Dee'],
      ],
    );
  });

  test('S1.2 empty months are left out', () {
    final sections = groupByMonth([
      _card('Ann', const LocalDate(2027, 2, 1)),
      _card('Ben', const LocalDate(2027, 6, 1)),
    ]);
    expect(sections, hasLength(2));
    expect(groupByMonth(const []), isEmpty);
  });
}
