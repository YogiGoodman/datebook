import 'package:datebook/data/services/system_settings/system_settings_service.dart';

final class FakeSystemSettingsService implements SystemSettingsService {
  var opened = 0;

  @override
  Future<void> openNotificationSettings() async => opened++;
}
