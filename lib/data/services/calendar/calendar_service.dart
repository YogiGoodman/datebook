import 'package:datebook/domain/contract/calendar_reader.dart';
import 'package:datebook/domain/contract/device_access.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:device_calendar_plus/device_calendar_plus.dart';

abstract interface class CalendarService {
  /// The access as it stands, without asking.
  Future<DeviceAccess> access();

  /// Shows the system prompt when it hasn't been answered (D32).
  Future<DeviceAccess> request();

  /// The device's calendars that can be read.
  Future<List<DeviceCalendarEntry>> calendars();

  /// The yearly all-day events in [calendarIds] in the year from [from].
  Future<List<CalendarEventEntry>> yearlyEvents(
    List<String> calendarIds, {
    required LocalDate from,
  });

  /// Datebook's page in the system settings, to turn Calendar on.
  Future<void> openSettings();
}

final class CalendarServiceLocal implements CalendarService {
  const CalendarServiceLocal();

  static DeviceCalendar get _plugin => DeviceCalendar.instance;

  static DeviceAccess _of(CalendarPermissionStatus status) => switch (status) {
    CalendarPermissionStatus.granted => DeviceAccess.allowed,
    CalendarPermissionStatus.notDetermined => DeviceAccess.notAsked,
    _ => DeviceAccess.declined,
  };

  @override
  Future<DeviceAccess> access() async => _of(await _plugin.hasPermissions());

  @override
  Future<DeviceAccess> request() async =>
      _of(await _plugin.requestPermissions());

  @override
  Future<List<DeviceCalendarEntry>> calendars() async => [
    for (final calendar in await _plugin.listCalendars())
      if (!calendar.hidden) (id: calendar.id, name: calendar.name),
  ];

  @override
  Future<List<CalendarEventEntry>> yearlyEvents(
    List<String> calendarIds, {
    required LocalDate from,
  }) async {
    if (calendarIds.isEmpty) return const [];
    final events = await _plugin.listEvents(
      DateTime(from.year, from.month, from.day),
      DateTime(from.year + 1, from.month, from.day),
      calendarIds: calendarIds,
    );
    return [
      for (final event in events)
        if (event.isAllDay &&
            event.recurrenceRule is YearlyRecurrence &&
            event.recurrenceRule!.interval == 1)
          (
            eventId: event.eventId,
            title: event.title,
            month: event.startDate.month,
            day: event.startDate.day,
          ),
    ];
  }

  @override
  Future<void> openSettings() => _plugin.openAppSettings();
}
