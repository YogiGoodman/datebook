import 'package:app_settings/app_settings.dart';
import 'package:datebook/data/services/system_settings/system_settings_service.dart';

final class SystemSettingsServiceLocal implements SystemSettingsService {
  const SystemSettingsServiceLocal();

  @override
  Future<void> openNotificationSettings() =>
      AppSettings.openAppSettings(type: AppSettingsType.notification);
}
