import 'package:datebook/domain/contract/entry_rules.dart';
import 'package:datebook/domain/contract/event_titles.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';

/// A calendar on the device, offered to pick from.
typedef DeviceCalendarEntry = ({String id, String name});

/// One occurrence of a yearly all-day event, as Calendar lists it.
typedef CalendarEventEntry = ({
  String eventId,
  String title,
  int month,
  int day,
});

/// A calendar of birthdays from Contacts, which Import from Contacts
/// already covers, so it isn't offered (spec 012 plan).
bool isBirthdaysCalendar(DeviceCalendarEntry calendar) =>
    calendar.name.trim().toLowerCase() == 'birthdays';

/// Yearly all-day events as preview cards, one per event even when it
/// occurs twice in the window, named from their titles as `.ics` files are
/// (spec 012 story 3).
ImportPreview readCalendarEvents(
  List<CalendarEventEntry> events, {
  required LocalDate today,
}) {
  final cards = <PreviewCard>[];
  final seen = <String>{};
  var skipped = 0;
  for (final event in events) {
    if (!seen.add(event.eventId)) continue;
    final titled = cardFromTitle(event.title);
    final date = acceptDate(month: event.month, day: event.day, today: today);
    if (titled == null || date == null) {
      skipped++;
      continue;
    }
    cards.add(
      PreviewCard(
        people: titled.people,
        kind: titled.kind,
        month: date.month,
        day: date.day,
        label: titled.label,
      ),
    );
  }
  return ImportPreview(cards: cards, skipped: skipped);
}
