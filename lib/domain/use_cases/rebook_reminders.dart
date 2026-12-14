import 'dart:async';

import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/data/services/notifications/notification_service.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/reminders/plan_reminders.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/domain/reminders/reminder_copy.dart';
import 'package:datebook/utils/clock.dart';
import 'package:datebook/utils/result.dart';

/// Makes the OS's pending notifications match a fresh plan (FR-011).
final class RebookReminders {
  RebookReminders({
    required this._cards,
    required this._settings,
    required this._notifications,
    required this._loadCopy,
    required this._clock,
  });

  final CardRepository _cards;
  final SettingsRepository _settings;
  final NotificationService _notifications;
  final Future<ReminderCopy> Function() _loadCopy;
  final Clock _clock;
  final _subscriptions = <StreamSubscription<Object?>>[];
  Future<Result<List<Reminder>>>? _running;
  Future<Result<List<Reminder>>>? _queued;

  /// Rebooks now and after every change to cards or reminder settings.
  void start() {
    void rebook(Object? _) => unawaited(call());
    _subscriptions.addAll([
      _cards.watchCards().listen(rebook),
      _settings.watchReminderSettings().listen(rebook),
    ]);
  }

  /// Requests made while a rebook runs share one more run after it.
  Future<Result<List<Reminder>>> call() {
    final running = _running;
    if (running == null) return _start();
    return _queued ??= running.then((_) {
      _queued = null;
      return _start();
    });
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }

  Future<Result<List<Reminder>>> _start() {
    final run = _rebook();
    _running = run;
    unawaited(
      run.whenComplete(() {
        if (identical(_running, run)) _running = null;
      }),
    );
    return run;
  }

  Future<Result<List<Reminder>>> _rebook() async {
    final List<Reminder> reminders;
    final String channelName;
    try {
      final cards = await _cards.loadCards();
      final settings = await _settings.loadReminderSettings();
      final now = LocalDateTime.fromDateTime(_clock.now());
      final copy = await _loadCopy();
      reminders = [
        for (final planned in planReminders(cards, now, settings))
          _write(planned, copy),
      ];
      channelName = copy.channelName();
    } on Object catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
    return switch (await _notifications.replaceAll(
      reminders,
      channelName: channelName,
    )) {
      Ok() => Result.ok(reminders),
      Err(:final error, :final stackTrace) => Result.err(error, stackTrace),
    };
  }

  static Reminder _write(PlannedReminder planned, ReminderCopy copy) =>
      Reminder(
        notificationId: planned.notificationId,
        fireAt: planned.fireAt,
        title: switch (planned.kind) {
          ReminderKind.digest => copy.digestTitle(planned.year, planned.month),
          ReminderKind.dayBefore => copy.nudgeTitle(),
        },
        body: switch (planned.kind) {
          ReminderKind.digest => copy.digestBody(
            planned.lines,
            isLastDigest: planned.isLastDigest,
          ),
          ReminderKind.dayBefore => copy.nudgeBody(planned.lines.single),
        },
        route: planned.route,
      );
}
