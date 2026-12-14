import 'package:datebook/data/services/time_zone/time_zone_service.dart';

final class FakeTimeZoneService implements TimeZoneService {
  FakeTimeZoneService([this.zone = 'Europe/London']);

  String zone;

  @override
  Future<String> currentZone() async => zone;
}
