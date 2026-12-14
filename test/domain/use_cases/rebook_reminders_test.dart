import 'dart:async';

import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/domain/reminders/reminder_settings.dart';
import 'package:datebook/domain/use_cases/rebook_reminders.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/builders/builders.dart';
import '../../../testing/fakes/fake_card_repository.dart';
import '../../../testing/fakes/fake_library.dart';
import '../../../testing/fakes/fake_notification_service.dart';
import '../../../testing/fakes/fake_reminder_copy.dart';
import '../../../testing/fakes/fake_settings_repository.dart';
import '../../../testing/fakes/fixed_clock.dart';

void main() {
  late FakeLibrary library;
  late FakeCardRepository cards;
  late FakeSettingsRepository settings;
  late FakeNotificationService notifications;
  late FixedClock clock;
  late RebookReminders rebook;

  setUp(() {
    library = FakeLibrary();
    clock = FixedClock(DateTime(2026, 12, 14, 12));
    cards = FakeCardRepository(library, clock);
    settings = FakeSettingsRepository(library);
    notifications = FakeNotificationService();
    rebook = RebookReminders(
      cards: cards,
      settings: settings,
      notifications: notifications,
      loadCopy: () async => FakeReminderCopy(),
      clock: clock,
    );
  });
  tearDown(() => rebook.dispose());

  List<(String, String)> pending() => [
    for (final reminder in notifications.pending.values)
      (reminder.title, reminder.body),
  ];

  test('S3.1 adding, editing and deleting a card rebooks', () async {
    rebook.start();
    final mum = aPerson();
    final birthday = anOccasion(month: 3, day: 2);

    await cards.saveCard(birthday, [mum]);
    await rebook();
    expect(pending(), [('2027-3', 'Mum (last)')]);

    await cards.savePerson(mum.copyWith(name: 'Mother'));
    await rebook();
    expect(pending(), [('2027-3', 'Mother (last)')]);

    await cards.deleteOccasion(birthday.id);
    await rebook();
    expect(pending(), isEmpty);
  });

  test('a change rebooks without being asked', () async {
    rebook.start();
    await rebook();
    final before = notifications.replaceCount;

    await cards.saveCard(anOccasion(), [aPerson()]);
    await rebook();

    expect(notifications.replaceCount, greaterThan(before));
    expect(notifications.pending, isNotEmpty);
  });

  test('S3.2 each rebook reads the time again', () async {
    await cards.saveCard(anOccasion(month: 12, day: 30), [aPerson()]);
    await rebook();
    final december = notifications.pending.values.single;
    expect(december.title, '2027-12');

    clock.time = DateTime(2027, 12, 24, 9, 1);
    await rebook();

    expect(notifications.pending.values.single.title, '2028-12');
  });

  test('S3.3 a month whose only date is deleted loses its digest', () async {
    final june = anOccasion(month: 6);
    await cards.saveCard(anOccasion(month: 3), [aPerson()]);
    await cards.saveCard(june, [aPerson()]);
    await rebook();
    expect(notifications.pending, hasLength(2));

    await cards.deleteOccasion(june.id);
    await rebook();

    expect([for (final r in notifications.pending.values) r.title], ['2027-3']);
  });

  test('S3.4 rebooking twice books the same reminders', () async {
    await cards.saveCard(anOccasion(), [aPerson(remindDayBefore: true)]);

    final first = await rebook();
    final second = await rebook();

    expect((second as Ok<List<Reminder>>).value, (first as Ok).value);
  });

  test('S6.1 settings changes rebook with the new settings', () async {
    rebook.start();
    await cards.saveCard(anOccasion(), [aPerson(remindDayBefore: true)]);
    await rebook();

    await settings.saveReminderSettings(
      const ReminderSettings(digestEnabled: false),
    );
    await rebook();

    expect(pending(), [('Tomorrow', 'Mum')]);
  });

  test('FR-011 requests during a rebook share one more run', () async {
    final gate = Completer<void>();
    notifications.gate = gate.future;

    final first = rebook();
    final second = rebook();
    final third = rebook();
    expect(identical(second, third), isTrue);
    gate.complete();
    await Future.wait([first, second, third]);

    expect(notifications.replaceCount, 2);
  });

  test('a booking failure is returned', () async {
    notifications.failWith = StateError('no permission');

    expect(await rebook(), isA<Err<List<Reminder>>>());
  });

  test('a failure before booking is returned and books nothing', () async {
    final failing = RebookReminders(
      cards: cards,
      settings: settings,
      notifications: notifications,
      loadCopy: () async => throw StateError('no locale'),
      clock: clock,
    );

    expect(await failing(), isA<Err<List<Reminder>>>());
    expect(notifications.replaceCount, 0);
  });

  test('reminders carry their words, time and route', () async {
    final card = anOccasion(kind: OccasionKind.birthday, month: 1, day: 1);
    await cards.saveCard(card, [aPerson(name: 'Ana', remindDayBefore: true)]);

    await rebook();

    final nudge = notifications.pending.values.firstWhere(
      (reminder) => reminder.title == 'Tomorrow',
    );
    expect(nudge.body, 'Ana');
    expect(nudge.route, '/coming-up?card=${card.id}');
    expect(notifications.channelName, 'Monthly digest');
  });
}
