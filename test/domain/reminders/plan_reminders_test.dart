import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/reminders/plan_reminders.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/domain/reminders/reminder_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/builders/builders.dart';

const settings = ReminderSettings();
const now = LocalDateTime(LocalDate(2026, 12, 14), 12, 0);

OccasionCard card({
  String name = 'Mum',
  int month = 3,
  int day = 2,
  int? year = 1966,
  OccasionKind kind = OccasionKind.birthday,
  bool nudge = false,
  List<String>? names,
}) => OccasionCard(
  occasion: anOccasion(kind: kind, month: month, day: day, year: year),
  people: [
    for (final name in names ?? [name])
      aPerson(name: name, remindDayBefore: nudge),
  ],
);

List<PlannedReminder> plan(
  List<OccasionCard> cards, {
  LocalDateTime at = now,
  ReminderSettings using = settings,
}) => planReminders(cards, at, using);

Iterable<PlannedReminder> digestsIn(List<PlannedReminder> plan) =>
    plan.where((reminder) => reminder.kind == ReminderKind.digest);

Iterable<PlannedReminder> nudgesIn(List<PlannedReminder> plan) =>
    plan.where((reminder) => reminder.kind == ReminderKind.dayBefore);

void main() {
  group('digests', () {
    test('S1.1 March is announced on 22 February at 09:00', () {
      final reminders = plan([card(month: 3, day: 2)]);

      expect(reminders, hasLength(1));
      expect(
        reminders.single.fireAt,
        const LocalDateTime(LocalDate(2027, 2, 22), 9, 0),
      );
      expect((reminders.single.year, reminders.single.month), (2027, 3));
    });

    test('S1.2 a year of digests starts with the next month still ahead', () {
      final reminders = plan([
        for (var month = 1; month <= 12; month++) card(month: month, day: 15),
      ]);

      expect(
        [for (final r in reminders) (r.year, r.month)],
        [for (var month = 1; month <= 12; month++) (2027, month)],
      );
    });

    test('S1.3 on 20 December, January is announced on 25 December', () {
      final reminders = plan([
        card(month: 1, day: 1),
      ], at: const LocalDateTime(LocalDate(2026, 12, 20), 9, 0));

      expect(
        reminders.first.fireAt,
        const LocalDateTime(LocalDate(2026, 12, 25), 9, 0),
      );
      expect((reminders.first.year, reminders.first.month), (2027, 1));
    });

    test('a digest due exactly now is not planned again', () {
      final reminders = plan([
        card(month: 1, day: 1),
      ], at: const LocalDateTime(LocalDate(2026, 12, 25), 9, 0));

      expect((reminders.first.year, reminders.first.month), (2028, 1));
    });

    test('S1.4 only months with dates get a digest', () {
      final reminders = plan([card(month: 6, day: 1), card(month: 6, day: 9)]);

      expect(reminders, hasLength(1));
      expect(reminders.single.month, 6);
      expect(reminders.single.lines, hasLength(2));
    });

    test('S2.1 lines are ordered by day, then names, with counts', () {
      final reminders = plan([
        card(name: 'Sam', month: 1, day: 20, year: null),
        card(
          names: ['Arjun', 'Priya'],
          kind: OccasionKind.anniversary,
          month: 1,
          day: 14,
          year: 2017,
        ),
        card(name: 'Mum', month: 1, day: 10, year: 1967),
        card(name: 'Leah', month: 1, day: 20, year: null),
      ]);

      final lines = reminders.single.lines;
      expect(
        [for (final line in lines) line.names],
        [
          ['Mum'],
          ['Arjun', 'Priya'],
          ['Leah'],
          ['Sam'],
        ],
      );
      expect([for (final line in lines) line.count], [60, 10, null, null]);
      expect(lines.first.on, const LocalDate(2027, 1, 10));
    });

    test('S2.4 an "In memory" line has no count', () {
      final reminders = plan([
        card(kind: OccasionKind.memorial, month: 4, day: 3, year: 1990),
      ]);

      expect(reminders.single.lines.single.count, isNull);
      expect(reminders.single.lines.single.kind, OccasionKind.memorial);
    });

    test('S2.5 29 February is on 28 February 2027', () {
      final reminders = plan([card(month: 2, day: 29, year: 1980)]);

      final line = reminders.single.lines.single;
      expect(line.on, const LocalDate(2027, 2, 28));
      expect(line.count, 47);
    });

    test('S2.6 only the last digest is marked last', () {
      final reminders = plan([card(month: 3), card(month: 5)]);

      expect([for (final r in reminders) r.isLastDigest], [false, true]);
    });

    test('the digest follows the chosen time and lead', () {
      final reminders = plan([
        card(month: 3, day: 2),
      ], using: const ReminderSettings(hour: 18, minute: 30, leadDays: 3));

      expect(
        reminders.single.fireAt,
        const LocalDateTime(LocalDate(2027, 2, 26), 18, 30),
      );
    });
  });

  group('nudges', () {
    test('S5.1 a nudge the evening before is planned at the digest time', () {
      final reminders = plan([
        card(name: 'Ana', month: 1, day: 1, year: null, nudge: true),
      ]);

      final nudge = nudgesIn(reminders).single;
      expect(nudge.fireAt, const LocalDateTime(LocalDate(2026, 12, 31), 9, 0));
      expect(nudge.lines.single.on, const LocalDate(2027, 1, 1));
    });

    test('S5.2 no nudge when it is off', () {
      expect(nudgesIn(plan([card(name: 'Ben')])), isEmpty);
    });

    test('S5.3 a couple gets one nudge if either person wants it', () {
      final couple = OccasionCard(
        occasion: anOccasion(kind: OccasionKind.anniversary),
        people: [
          aPerson(name: 'Sam'),
          aPerson(name: 'Leah', remindDayBefore: true),
        ],
      );

      expect(nudgesIn(plan([couple])), hasLength(1));
    });

    test('nudges stop at the end of the last digest month', () {
      final reminders = plan([card(month: 12, day: 20, nudge: true)]);

      expect(
        [for (final r in nudgesIn(reminders)) r.lines.single.on],
        [const LocalDate(2026, 12, 20), const LocalDate(2027, 12, 20)],
      );
    });

    test('a nudge whose time has passed waits for next year', () {
      final reminders = plan([
        card(month: 12, day: 15, nudge: true),
      ], at: const LocalDateTime(LocalDate(2026, 12, 14), 9, 1));

      expect(
        [for (final r in nudgesIn(reminders)) r.lines.single.on],
        [const LocalDate(2027, 12, 15)],
      );
    });

    test('S6.1 with the digest off only nudges are planned', () {
      final reminders = plan([
        card(name: 'Ana', month: 1, day: 1, nudge: true),
        card(name: 'Ben'),
      ], using: const ReminderSettings(digestEnabled: false));

      expect(digestsIn(reminders), isEmpty);
      expect(nudgesIn(reminders), hasLength(1));
    });
  });

  group('limits, ids and routes', () {
    test('S4.1 never plans more than 64, keeping every digest', () {
      final cards = [
        for (var i = 0; i < 80; i++)
          card(month: i % 12 + 1, day: i % 28 + 1, nudge: true),
      ];

      final reminders = plan(cards);

      expect(reminders, hasLength(64));
      expect(digestsIn(reminders), hasLength(12));
      final kept = nudgesIn(reminders).map((r) => r.fireAt).toList();
      final all = nudgesIn(
        plan(cards, using: const ReminderSettings(maxPending: 1000)),
      ).map((r) => r.fireAt).toList();
      expect(kept, all.take(52));
    });

    test('a cap below the digest count keeps the digests only', () {
      final reminders = plan([
        card(month: 1, nudge: true),
        card(month: 2),
      ], using: const ReminderSettings(maxPending: 1));

      expect(nudgesIn(reminders), isEmpty);
    });

    test('the plan is sorted by fire time', () {
      final reminders = plan([
        card(month: 5, nudge: true),
        card(month: 1, day: 1, nudge: true),
      ]);

      final times = [for (final r in reminders) r.fireAt];
      expect(times, [...times]..sort());
    });

    test('FR-003 keys and ids are stable and unique', () {
      final cards = [
        for (var i = 0; i < 80; i++)
          card(month: i % 12 + 1, day: i % 28 + 1, nudge: true),
      ];

      final first = plan(
        cards,
        using: const ReminderSettings(maxPending: 1000),
      );
      final second = plan(
        cards,
        using: const ReminderSettings(maxPending: 1000),
      );

      expect(second, first);
      expect(first.map((r) => r.key).toSet(), hasLength(first.length));
      expect(
        first.map((r) => r.notificationId).toSet(),
        hasLength(first.length),
      );
      final january = digestsIn(first).first;
      expect((january.key, january.notificationId), ('digest-2027-01', 202701));
      for (final nudge in nudgesIn(first)) {
        expect(nudge.notificationId, inInclusiveRange(1 << 30, (1 << 31) - 1));
        expect(nudge.notificationId, nudgeNotificationId(nudge.key));
      }
    });

    test('FR-003 the id for "a" is its FNV-1a, 0xe40c292c, above 2^30', () {
      expect(
        nudgeNotificationId('a'),
        (1 << 30) | (0xe40c292c & ((1 << 30) - 1)),
      );
    });

    test('S7.1 a digest opens its month', () {
      expect(
        plan([card(month: 1, day: 5)]).single.route,
        '/coming-up?month=2027-01',
      );
    });

    test('S7.2 a nudge opens its card', () {
      final ana = card(month: 1, day: 1, nudge: true);

      final nudge = nudgesIn(plan([ana])).single;

      expect(nudge.route, '/coming-up?card=${ana.occasion.id}');
      expect(nudge.key, 'nudge-${ana.occasion.id}-2027-01-01');
    });
  });
}
