import 'package:package_info_plus/package_info_plus.dart';

abstract interface class AppInfoService {
  /// The version people see in the stores, such as `1.0.0`.
  Future<String> version();
}

final class AppInfoServiceLocal implements AppInfoService {
  const AppInfoServiceLocal();

  @override
  Future<String> version() async => (await PackageInfo.fromPlatform()).version;
}
