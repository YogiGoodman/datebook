import 'dart:convert';

import 'package:datebook/domain/dates/date_rules.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/domain/reminders/reminder_settings.dart';

/// Every reminder to book from [now], sorted by fire time (FR-001).
List<PlannedReminder> planReminders(
  List<OccasionCard> cards,
  LocalDateTime now,
  ReminderSettings settings,
) {
  final months = _bookableMonths(now, settings);
  final digests = settings.digestEnabled
      ? _digests(cards, months, settings)
      : <PlannedReminder>[];
  final (lastYear, lastMonth) = months.last;
  final horizonEnd = LocalDate(
    lastYear,
    lastMonth,
    daysInMonth(lastYear, lastMonth),
  );
  final nudges = _nudges(cards, now, horizonEnd, settings)..sort(_byFireTime);
  final room = settings.maxPending - digests.length;
  return [...digests, ...nudges.take(room < 0 ? 0 : room)]..sort(_byFireTime);
}

int digestNotificationId(int year, int month) => year * 100 + month;

/// FNV-1a of [key], kept between 2^30 and 2^31 so it never meets a digest id
/// and stays a positive 32-bit int on Android (FR-003).
int nudgeNotificationId(String key) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(key)) {
    hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
  }
  return (1 << 30) | (hash & ((1 << 30) - 1));
}

List<(int, int)> _bookableMonths(LocalDateTime now, ReminderSettings settings) {
  final months = <(int, int)>[];
  var (year, month) = (now.date.year, now.date.month);
  while (months.length < settings.horizonMonths) {
    if (_digestTime(year, month, settings).isAfter(now)) {
      months.add((year, month));
    }
    (year, month) = month == 12 ? (year + 1, 1) : (year, month + 1);
  }
  return months;
}

LocalDateTime _digestTime(int year, int month, ReminderSettings settings) =>
    LocalDateTime(
      LocalDate(year, month, 1).addDays(-settings.leadDays),
      settings.hour,
      settings.minute,
    );

List<PlannedReminder> _digests(
  List<OccasionCard> cards,
  List<(int, int)> months,
  ReminderSettings settings,
) {
  final digests = <PlannedReminder>[];
  for (final (year, month) in months) {
    final lines = [
      for (final card in cards)
        if (card.occasion.month == month)
          _line(card, occurrenceInYear(year, month, card.occasion.day)),
    ]..sort(_byDayThenNames);
    if (lines.isEmpty) continue;
    final yearMonth = '$year-${_two(month)}';
    digests.add(
      PlannedReminder(
        kind: ReminderKind.digest,
        key: 'digest-$yearMonth',
        notificationId: digestNotificationId(year, month),
        fireAt: _digestTime(year, month, settings),
        year: year,
        month: month,
        lines: lines,
        isLastDigest: false,
        route: '/coming-up?month=$yearMonth',
      ),
    );
  }
  if (digests.isNotEmpty) {
    digests.last = digests.last.copyWith(isLastDigest: true);
  }
  return digests;
}

List<PlannedReminder> _nudges(
  List<OccasionCard> cards,
  LocalDateTime now,
  LocalDate horizonEnd,
  ReminderSettings settings,
) {
  final nudges = <PlannedReminder>[];
  for (final card in cards.where((card) => card.remindDayBefore)) {
    final OccasionCard(:occasion) = card;
    for (
      var on = nextOccurrence(occasion.month, occasion.day, now.date);
      !on.isAfter(horizonEnd);
      on = occurrenceInYear(on.year + 1, occasion.month, occasion.day)
    ) {
      final fireAt = LocalDateTime(
        on.addDays(-1),
        settings.hour,
        settings.minute,
      );
      if (!fireAt.isAfter(now)) continue;
      final key = 'nudge-${occasion.id}-$on';
      nudges.add(
        PlannedReminder(
          kind: ReminderKind.dayBefore,
          key: key,
          notificationId: nudgeNotificationId(key),
          fireAt: fireAt,
          year: on.year,
          month: on.month,
          lines: [_line(card, on)],
          isLastDigest: false,
          route: '/coming-up?card=${occasion.id}',
        ),
      );
    }
  }
  return nudges;
}

ReminderLine _line(OccasionCard card, LocalDate on) => ReminderLine(
  kind: card.occasion.kind,
  names: [for (final person in card.people) person.name],
  on: on,
  count: countAt(
    sinceYear: card.occasion.year,
    occurrence: on,
    isMemorial: card.occasion.kind == OccasionKind.memorial,
  ),
  label: card.occasion.label,
);

int _byFireTime(PlannedReminder a, PlannedReminder b) {
  final byTime = a.fireAt.compareTo(b.fireAt);
  return byTime != 0 ? byTime : a.key.compareTo(b.key);
}

int _byDayThenNames(ReminderLine a, ReminderLine b) {
  final byDay = a.on.compareTo(b.on);
  return byDay != 0 ? byDay : a.names.join().compareTo(b.names.join());
}

String _two(int value) => value.toString().padLeft(2, '0');
