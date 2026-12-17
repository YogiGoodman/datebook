import 'package:datebook/domain/contract/entry_rules.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/search/fold.dart';

/// Whether Datebook may read Contacts.
enum ContactsAccess { notAsked, allowed, declined }

/// A birthday or anniversary on a contact.
typedef ContactDate = ({OccasionKind kind, int month, int day, int? year});

/// One contact as Contacts gives it: [partners] are the names it lists as
/// spouse or partner.
typedef ContactEntry = ({
  String id,
  String name,
  List<ContactDate> dates,
  List<String> partners,
});

/// Contacts as preview cards (spec 012 story 1). An anniversary is one
/// shared card when either contact names the other as a partner and both
/// have it on the same day (story 1.5); otherwise each contact has its own.
ImportPreview readContacts(
  List<ContactEntry> contacts, {
  required LocalDate today,
}) {
  final cards = <PreviewCard>[];
  var skipped = 0;
  final paired = <String>{};
  for (final contact in contacts) {
    final name = acceptName(contact.name);
    for (final date in contact.dates) {
      final accepted = acceptDate(
        month: date.month,
        day: date.day,
        year: date.year,
        today: today,
      );
      if (name == null || accepted == null) {
        skipped++;
        continue;
      }
      final key = '${contact.id}/${date.month}-${date.day}';
      if (date.kind == OccasionKind.anniversary && paired.contains(key)) {
        continue;
      }
      final people = [_person(contact, name)];
      var year = accepted.year;
      if (date.kind == OccasionKind.anniversary) {
        final partner = _partner(contact, date, contacts);
        if (partner != null) {
          paired.add('${partner.contact.id}/${date.month}-${date.day}');
          people.add(_person(partner.contact, partner.name));
          year ??= acceptDate(
            month: date.month,
            day: date.day,
            year: partner.year,
            today: today,
          )?.year;
        }
      }
      cards.add(
        PreviewCard(
          people: people,
          kind: date.kind,
          month: accepted.month,
          day: accepted.day,
          year: year,
        ),
      );
    }
  }
  return ImportPreview(cards: cards, skipped: skipped);
}

PreviewPerson _person(ContactEntry contact, String name) =>
    PreviewPerson(name: name, contactId: contact.id, ref: contact.id);

({ContactEntry contact, String name, int? year})? _partner(
  ContactEntry contact,
  ContactDate date,
  List<ContactEntry> contacts,
) {
  final ownName = fold(contact.name.trim());
  final named = {for (final p in contact.partners) fold(p.trim())};
  for (final other in contacts) {
    if (other.id == contact.id) continue;
    final name = acceptName(other.name);
    if (name == null) continue;
    final linked =
        named.contains(fold(name)) ||
        other.partners.any((p) => fold(p.trim()) == ownName);
    if (!linked) continue;
    for (final theirs in other.dates) {
      if (theirs.kind == OccasionKind.anniversary &&
          theirs.month == date.month &&
          theirs.day == date.day) {
        return (contact: other, name: name, year: theirs.year);
      }
    }
  }
  return null;
}
