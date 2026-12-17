import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

CardView aCardView({
  OccasionKind kind = OccasionKind.birthday,
  List<String> names = const ['Mum Jones'],
  LocalDate on = const LocalDate(2026, 12, 10),
  int daysAway = 3,
  int? count = 60,
  String? label,
  List<CircleMark> circles = const [],
}) => CardView(
  occasionId: 'id',
  kind: kind,
  names: names,
  color: CardColor.peach,
  on: on,
  daysAway: daysAway,
  circles: circles,
  count: count,
  label: label,
);

const family = CircleMark(id: 'family', name: 'Family', color: CardColor.sage);
const work = CircleMark(id: 'work', name: 'Work', color: CardColor.sky);

void main() {
  late CardWords words;
  final strings = lookupAppLocalizations(const Locale('en'));

  setUpAll(initializeDateFormatting);

  setUp(() => words = CardWords(strings, 'en_GB'));

  group('countdown', () {
    test('S1.2 a date today reads "Today"', () {
      expect(words.countdown(0), 'Today');
    });

    test('tomorrow reads "Tomorrow"', () {
      expect(words.countdown(1), 'Tomorrow');
    });

    test('later dates count days', () {
      expect(words.countdown(3), 'In 3 days');
      expect(words.countdown(364), 'In 364 days');
    });
  });

  group('shareLine', () {
    test('D124 says the meaning and the date, never the countdown', () {
      expect(words.shareLine(aCardView()), 'Turns 60 · 10 December');
      expect(
        words.shareLine(aCardView(kind: OccasionKind.memorial, count: null)),
        'In memory · 10 December',
      );
    });

    test('an Other date without a label shows the date alone', () {
      expect(
        words.shareLine(aCardView(kind: OccasionKind.other, count: null)),
        '10 December',
      );
    });
  });

  test('S1.6 Mum\'s birthday reads as the spec shows', () {
    final card = aCardView();

    expect(words.names(card), 'Mum Jones');
    expect(CardWords.initials(card.names), 'MJ');
    expect(words.tileMonth(card.on), 'DEC');
    expect(words.tileDay(card.on), '10');
    expect(words.meaning(card), 'Turns 60');
    expect(words.detail(card), 'Birthday · Thursday');
  });

  group('card words table', () {
    test('a birthday without a year', () {
      final card = aCardView(count: null);

      expect(words.meaning(card), 'Birthday');
      expect(words.detail(card), 'Thursday');
    });

    test('S1.4 a shared anniversary', () {
      final card = aCardView(
        kind: OccasionKind.anniversary,
        names: ['Sam', 'Leah'],
        on: const LocalDate(2027, 6, 1),
        count: 10,
      );

      expect(words.names(card), 'Sam & Leah');
      expect(words.meaning(card), '10 years');
      expect(words.detail(card), 'Anniversary · Tuesday');
    });

    test('a first anniversary is singular', () {
      final card = aCardView(kind: OccasionKind.anniversary, count: 1);

      expect(words.meaning(card), '1 year');
    });

    test('an anniversary without a year', () {
      final card = aCardView(kind: OccasionKind.anniversary, count: null);

      expect(words.meaning(card), 'Anniversary');
      expect(words.detail(card), 'Thursday');
    });

    test('S1.5 an "In memory" day has no number', () {
      final card = aCardView(
        kind: OccasionKind.memorial,
        names: ['Gran'],
        count: null,
      );

      expect(words.meaning(card), 'In memory');
      expect(words.detail(card), 'Thursday');
      expect(words.sentence(card), isNot(matches(RegExp(r'\d+ (year|turn)'))));
    });

    test('another day shows its label', () {
      final card = aCardView(
        kind: OccasionKind.other,
        label: 'Name day',
        count: 30,
      );

      expect(words.meaning(card), 'Name day');
      expect(words.detail(card), 'Thursday');
    });
  });

  group('D61 circle label', () {
    test('none without a circle', () {
      expect(words.circleLabel(aCardView()), isNull);
    });

    test('the circle\'s name for one', () {
      expect(words.circleLabel(aCardView(circles: [family])), 'Family');
    });

    test('"+1" for a second circle', () {
      expect(
        words.circleLabel(aCardView(circles: [family, work])),
        'Family +1',
      );
    });
  });

  group('FR-003 screen-reader sentence', () {
    test('reads the card as one sentence', () {
      expect(
        words.sentence(aCardView(circles: [family])),
        'Mum Jones, Turns 60, Thursday 10 December, In 3 days, Family',
      );
    });

    test('leaves out the circle when there is none', () {
      expect(
        words.sentence(aCardView()),
        'Mum Jones, Turns 60, Thursday 10 December, In 3 days',
      );
    });

    test('uses the device region for the date', () {
      expect(
        CardWords(strings, 'en_US').sentence(aCardView()),
        'Mum Jones, Turns 60, Thursday, December 10, In 3 days',
      );
    });
  });

  group('initials', () {
    test('first and last words of one name', () {
      expect(CardWords.initials(['mary anne jones']), 'MJ');
    });

    test('one letter for a one-word name', () {
      expect(CardWords.initials(['Mum']), 'M');
    });

    test('each person\'s first letter on a shared card', () {
      expect(CardWords.initials(['Sam', 'Leah']), 'SL');
    });

    test('a whole grapheme, not half of one', () {
      expect(CardWords.initials(['Émile Zola']), 'ÉZ');
      expect(CardWords.initials(['👩🏽 Ana']), '👩🏽A');
    });
  });
}
