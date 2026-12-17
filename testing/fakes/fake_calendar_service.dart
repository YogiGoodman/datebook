import 'package:datebook/data/services/calendar/calendar_service.dart';
import 'package:datebook/domain/contract/calendar_reader.dart';
import 'package:datebook/domain/contract/device_access.dart';
import 'package:datebook/domain/dates/local_date.dart';

final class FakeCalendarService implements CalendarService {
  FakeCalendarService({
    this.status = DeviceAccess.notAsked,
    this.answer = DeviceAccess.allowed,
    this.deviceCalendars = const [],
    this.events = const {},
  });

  DeviceAccess status;

  /// What the person answers when the prompt shows.
  DeviceAccess answer;
  List<DeviceCalendarEntry> deviceCalendars;

  /// Each calendar's yearly events, by calendar id.
  Map<String, List<CalendarEventEntry>> events;
  var prompts = 0;
  var settingsOpened = 0;
  List<String>? asked;

  @override
  Future<DeviceAccess> access() async => status;

  @override
  Future<DeviceAccess> request() async {
    if (status == DeviceAccess.notAsked) {
      prompts++;
      status = answer;
    }
    return status;
  }

  @override
  Future<List<DeviceCalendarEntry>> calendars() async => deviceCalendars;

  @override
  Future<List<CalendarEventEntry>> yearlyEvents(
    List<String> calendarIds, {
    required LocalDate from,
  }) async {
    asked = calendarIds;
    return [for (final id in calendarIds) ...?events[id]];
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}
