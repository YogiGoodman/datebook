import 'package:datebook/data/services/contacts/contacts_service.dart';
import 'package:datebook/domain/contract/contacts_reader.dart';

final class FakeContactsService implements ContactsService {
  FakeContactsService({
    this.status = ContactsAccess.notAsked,
    this.answer = ContactsAccess.allowed,
    this.contacts = const [],
  });

  ContactsAccess status;

  /// What the person answers when the prompt shows.
  ContactsAccess answer;
  List<ContactEntry> contacts;
  var prompts = 0;
  var settingsOpened = 0;

  @override
  Future<ContactsAccess> access() async => status;

  @override
  Future<ContactsAccess> request() async {
    if (status == ContactsAccess.notAsked) {
      prompts++;
      status = answer;
    }
    return status;
  }

  @override
  Future<List<ContactEntry>> read() async =>
      status == ContactsAccess.allowed ? contacts : const [];

  @override
  Future<void> openSettings() async => settingsOpened++;
}
