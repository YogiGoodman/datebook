import 'package:datebook/data/services/contacts/contacts_service.dart';
import 'package:datebook/domain/contract/contacts_reader.dart';
import 'package:datebook/domain/contract/device_access.dart';

final class FakeContactsService implements ContactsService {
  FakeContactsService({
    this.status = DeviceAccess.notAsked,
    this.answer = DeviceAccess.allowed,
    this.contacts = const [],
  });

  DeviceAccess status;

  /// What the person answers when the prompt shows.
  DeviceAccess answer;
  List<ContactEntry> contacts;

  /// Numbers by contact id.
  Map<String, String> phones = {};

  /// Names by contact id, as Contacts holds them.
  Map<String, String> names = {};

  /// What the next system picker returns; null is Cancel.
  PickedContact? picked;
  var picks = 0;
  var prompts = 0;
  var settingsOpened = 0;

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
  Future<List<ContactEntry>> read() async =>
      status == DeviceAccess.allowed ? contacts : const [];

  @override
  Future<String?> phoneOf(String contactId) async =>
      status == DeviceAccess.allowed ? phones[contactId] : null;

  @override
  Future<PickedContact?> pick() async {
    picks++;
    return picked;
  }

  @override
  Future<String?> nameOf(String contactId) async =>
      status == DeviceAccess.allowed ? names[contactId] : null;

  @override
  Future<void> openSettings() async => settingsOpened++;
}
