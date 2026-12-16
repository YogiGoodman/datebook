import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/ui/core/localization/reminder_copy_l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

ReminderLine line(
  String names, {
  OccasionKind kind = OccasionKind.birthday,
  int month = 1,
  int day = 10,
  int? count,
  String? label,
}) => ReminderLine(
  kind: kind,
  names: names.split('+'),
  on: LocalDate(2027, month, day),
  count: count,
  label: label,
);

void main() {
  late ReminderCopyL10n copy;

  setUpAll(() async {
    copy = await ReminderCopyL10n.forLocales([const Locale('en', 'GB')]);
  });

  test('S2.1 four dates name two and count the rest', () {
    final body = copy.digestBody([
      line('Mum', count: 60),
      line('Arjun+Priya', kind: OccasionKind.anniversary, day: 14, count: 10),
      line('Sam', day: 20),
      line('Leah', day: 25),
    ], isLastDigest: false);

    expect(copy.digestTitle(2027, 1), 'January');
    expect(
      body,
      "Mum turns 60 on 10 January, Arjun & Priya's anniversary on 14 January "
      '(10 years) and 2 more.',
    );
  });

  test('S2.2 two dates are both named', () {
    expect(
      copy.digestBody([line('A'), line('B')], isLastDigest: false),
      "A's birthday on 10 January and B's birthday on 10 January.",
    );
  });

  test('S2.3 three dates are all named', () {
    expect(
      copy.digestBody([line('A'), line('B'), line('C')], isLastDigest: false),
      "A's birthday on 10 January, B's birthday on 10 January and "
      "C's birthday on 10 January.",
    );
  });

  test('S2.4 an "In memory" date is gentle and has no number', () {
    expect(
      copy.digestBody([
        line('Grandad', kind: OccasionKind.memorial, month: 4, day: 3),
      ], isLastDigest: false),
      'Remembering Grandad on 3 April.',
    );
  });

  test('S2.5 29 February reads 28 February in 2027', () {
    expect(
      copy.digestBody([
        line('Mum', month: 2, day: 28, count: 47),
      ], isLastDigest: false),
      'Mum turns 47 on 28 February.',
    );
  });

  test('S2.6 the last digest asks to open the app', () {
    expect(
      copy.digestBody([line('A')], isLastDigest: true),
      "A's birthday on 10 January. Open Datebook to keep your reminders going.",
    );
  });

  test('anniversaries and named days read naturally', () {
    expect(
      copy.digestBody([
        line('Sam+Leah', kind: OccasionKind.anniversary, count: 1),
        line('Sam+Leah', kind: OccasionKind.anniversary),
        line('Ana', kind: OccasionKind.other, label: 'Name day'),
      ], isLastDigest: false),
      "Sam & Leah's anniversary on 10 January (1 year), "
      "Sam & Leah's anniversary on 10 January and "
      "Ana's Name day on 10 January.",
    );
  });

  test('S5.1 nudges say tomorrow', () {
    expect(copy.nudgeTitle(), 'Tomorrow');
    expect(copy.nudgeBody(line('Ana')), "Ana's birthday is tomorrow.");
    expect(copy.nudgeBody(line('Ana', count: 30)), 'Ana turns 30 tomorrow.');
    expect(
      copy.nudgeBody(
        line('Sam+Leah', kind: OccasionKind.anniversary, count: 10),
      ),
      "Sam & Leah's anniversary is tomorrow (10 years).",
    );
    expect(
      copy.nudgeBody(line('Sam+Leah', kind: OccasionKind.anniversary)),
      "Sam & Leah's anniversary is tomorrow.",
    );
    expect(
      copy.nudgeBody(line('Grandad', kind: OccasionKind.memorial)),
      'Remembering Grandad tomorrow.',
    );
    expect(
      copy.nudgeBody(line('Ana', kind: OccasionKind.other, label: 'Name day')),
      "Ana's Name day is tomorrow.",
    );
  });

  test('three names on one card join with commas and an ampersand', () {
    expect(copy.nudgeBody(line('A+B+C')), "A, B & C's birthday is tomorrow.");
  });

  test('US English puts the month first', () async {
    final us = await ReminderCopyL10n.forLocales([const Locale('en', 'US')]);

    expect(
      us.digestBody([line('Mum', count: 60)], isLastDigest: false),
      'Mum turns 60 on January 10.',
    );
  });

  test('an unsupported language falls back to English', () async {
    final fallback = await ReminderCopyL10n.forLocales([const Locale('xx')]);

    expect(fallback.nudgeTitle(), 'Tomorrow');
    expect(fallback.channelName(), 'Monthly digest');
  });
}
