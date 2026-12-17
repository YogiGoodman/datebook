import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/data/repositories/settings/settings_repository.dart';
import 'package:datebook/data/services/notifications/notification_service.dart';
import 'package:datebook/domain/models/occasion.dart';

/// The one explanation before the system asks for notifications, after a
/// card is saved (spec 007 story 4, D32, D35), which also offers the
/// day-before nudge, on unless turned off (C11, A34).
final class ExplainNotifications {
  ExplainNotifications({
    required this._settings,
    required this._cards,
    required this._notifications,
    required this._rebook,
  });

  final SettingsRepository _settings;
  final CardRepository _cards;
  final NotificationService _notifications;
  final Future<void> Function() _rebook;

  /// Only once, and never when notifications are already allowed.
  Future<bool> isDue() async =>
      !await _settings.readFlag(SettingsFlag.notificationsExplained) &&
      !await _notifications.areAllowed();

  /// Turn on shows the system prompt and, if allowed, rebooks at once: iOS
  /// keeps nothing booked before permission. Either answer is final.
  /// [dayBefore] sets the nudge for everyone so far and for new cards.
  Future<void> answer({required bool turnOn, required bool dayBefore}) async {
    await _settings.writeFlag(SettingsFlag.notificationsExplained, value: true);
    await _settings.writeFlag(
      SettingsFlag.dayBeforeByDefault,
      value: dayBefore,
    );
    await _remindEveryone(dayBefore: dayBefore);
    if (!turnOn) return;
    await _settings.writeFlag(SettingsFlag.notificationsAsked, value: true);
    if (await _notifications.requestPermission()) await _rebook();
  }

  /// "In memory" days start without the nudge (spec 007 story 2.3).
  Future<void> _remindEveryone({required bool dayBefore}) async {
    final people = {
      for (final card in await _cards.loadCards())
        if (card.occasion.kind != OccasionKind.memorial)
          for (final person in card.people)
            if (person.remindDayBefore != dayBefore) person.id: person,
    };
    for (final person in people.values) {
      await _cards.savePerson(person.copyWith(remindDayBefore: dayBefore));
    }
  }
}
