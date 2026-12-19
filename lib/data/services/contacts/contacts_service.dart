import 'package:datebook/domain/contract/contacts_reader.dart';
import 'package:datebook/domain/contract/device_access.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

/// A contact chosen in the system picker (spec 019).
typedef PickedContact = ({String id, String name});

abstract interface class ContactsService {
  /// The access as it stands, without asking.
  Future<DeviceAccess> access();

  /// Shows the system prompt when it hasn't been answered (D32).
  Future<DeviceAccess> request();

  /// Every contact with a birthday or an anniversary; iOS's limited access
  /// gives only the contacts the person chose.
  Future<List<ContactEntry>> read();

  /// The contact's mobile number, else its first; null without access or
  /// a number. Read when needed, never stored (spec 012 FR-005).
  Future<String?> phoneOf(String contactId);

  /// The system contact picker, which needs no permission; null when
  /// cancelled (spec 019 FR-002).
  Future<PickedContact?> pick();

  /// The contact's name, read when shown and never stored; null without
  /// access or a match (spec 019 FR-004).
  Future<String?> nameOf(String contactId);

  /// Datebook's page in the system settings, to turn Contacts on.
  Future<void> openSettings();
}

final class ContactsServiceLocal implements ContactsService {
  const ContactsServiceLocal();

  static const _partners = {
    RelationLabel.spouse,
    RelationLabel.partner,
    RelationLabel.domesticPartner,
    RelationLabel.husband,
    RelationLabel.wife,
  };

  static DeviceAccess _of(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.limited => DeviceAccess.allowed,
    PermissionStatus.notDetermined => DeviceAccess.notAsked,
    _ => DeviceAccess.declined,
  };

  @override
  Future<DeviceAccess> access() async =>
      _of(await FlutterContacts.permissions.check(PermissionType.read));

  @override
  Future<DeviceAccess> request() async =>
      _of(await FlutterContacts.permissions.request(PermissionType.read));

  @override
  Future<List<ContactEntry>> read() async {
    final contacts = await FlutterContacts.getAll(
      properties: {
        ContactProperty.name,
        ContactProperty.event,
        ContactProperty.relation,
      },
    );
    return [
      for (final contact in contacts)
        if (contact.id case final id?)
          if (_dates(contact) case final dates when dates.isNotEmpty)
            (
              id: id,
              name: contact.displayName ?? '',
              dates: dates,
              partners: [
                for (final relation in contact.relations)
                  if (_partners.contains(relation.label.label)) relation.name,
              ],
            ),
    ];
  }

  static List<ContactDate> _dates(Contact contact) => [
    for (final event in contact.events)
      if (switch (event.label.label) {
            EventLabel.birthday => OccasionKind.birthday,
            EventLabel.anniversary => OccasionKind.anniversary,
            _ => null,
          }
          case final kind?)
        (kind: kind, month: event.month, day: event.day, year: event.year),
  ];

  @override
  Future<String?> phoneOf(String contactId) async {
    if (await access() != DeviceAccess.allowed) return null;
    final contact = await FlutterContacts.get(
      contactId,
      properties: {ContactProperty.phone},
    );
    final phones = contact?.phones ?? const <Phone>[];
    if (phones.isEmpty) return null;
    return phones
        .firstWhere(
          (phone) => phone.label.label == PhoneLabel.mobile,
          orElse: () => phones.first,
        )
        .number;
  }

  @override
  Future<PickedContact?> pick() async {
    try {
      final contact = await FlutterContacts.native.showPicker();
      if (contact?.id case final id?) {
        return (id: id, name: contact?.displayName ?? '');
      }
    } on PlatformException {
      return null;
    }
    return null;
  }

  @override
  Future<String?> nameOf(String contactId) async {
    if (await access() != DeviceAccess.allowed) return null;
    try {
      final contact = await FlutterContacts.get(
        contactId,
        properties: {ContactProperty.name},
      );
      return contact?.displayName;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> openSettings() => FlutterContacts.permissions.openSettings();
}
