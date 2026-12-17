import 'package:url_launcher/url_launcher.dart';

/// Hands a number to the system Phone and Messages apps (spec 012 story 4).
abstract interface class PhoneService {
  Future<void> call(String number);
  Future<void> message(String number);
}

final class PhoneServiceLocal implements PhoneService {
  const PhoneServiceLocal();

  // Contacts keeps numbers as typed, with spaces and brackets.
  static String _dialable(String number) =>
      number.replaceAll(RegExp(r'[^0-9+*#]'), '');

  @override
  Future<void> call(String number) async {
    await launchUrl(Uri(scheme: 'tel', path: _dialable(number)));
  }

  @override
  Future<void> message(String number) async {
    await launchUrl(Uri(scheme: 'sms', path: _dialable(number)));
  }
}
