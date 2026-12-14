import 'package:flutter_timezone/flutter_timezone.dart';

abstract interface class TimeZoneService {
  /// The device's IANA zone, such as `Europe/London`.
  Future<String> currentZone();
}

final class TimeZoneServiceLocal implements TimeZoneService {
  const TimeZoneServiceLocal();

  @override
  Future<String> currentZone() async =>
      (await FlutterTimezone.getLocalTimezone()).identifier;
}
