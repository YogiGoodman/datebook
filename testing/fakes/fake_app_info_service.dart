import 'package:datebook/data/services/app_info/app_info_service.dart';

final class FakeAppInfoService implements AppInfoService {
  const FakeAppInfoService([this._version = '1.2.3']);

  final String _version;

  @override
  Future<String> version() async => _version;
}
