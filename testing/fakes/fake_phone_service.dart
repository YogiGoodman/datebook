import 'package:datebook/data/services/phone/phone_service.dart';

final class FakePhoneService implements PhoneService {
  final calls = <String>[];
  final messages = <String>[];

  @override
  Future<void> call(String number) async => calls.add(number);

  @override
  Future<void> message(String number) async => messages.add(number);
}
