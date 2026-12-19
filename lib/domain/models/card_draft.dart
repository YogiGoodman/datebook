import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'card_draft.freezed.dart';

/// Someone on a card being edited: an existing person, or a new one whose
/// id is made when the draft starts. [photoPath] is a file name, as on
/// `Person`; [contactId] links the person to a contact (spec 019).
@freezed
abstract class DraftPerson with _$DraftPerson {
  const factory DraftPerson({
    required String id,
    required String name,
    String? photoPath,
    String? contactId,
  }) = _DraftPerson;
}

/// A card as the editor holds it until Save (spec 007).
@freezed
abstract class CardDraft with _$CardDraft {
  const factory CardDraft({
    required String occasionId,

    /// One, or two for an anniversary (D70).
    required List<DraftPerson> people,
    required OccasionKind kind,

    /// The first person's colour; a card takes its first person's (D06).
    required CardColor color,
    int? month,
    int? day,
    int? year,
    String? label,

    /// An anniversary's own photo; other kinds use the first person's
    /// (spec 018).
    String? photoPath,

    /// The circles every person on the card is in (D111).
    @Default(<String>{}) Set<String> circleIds,
    @Default(false) bool remindDayBefore,
  }) = _CardDraft;

  const CardDraft._();

  /// A name for everyone, a month and day (story 1.2), and a label for an
  /// other date.
  bool get isComplete =>
      people.isNotEmpty &&
      people.every((person) => person.name.trim().isNotEmpty) &&
      month != null &&
      day != null &&
      (kind != OccasionKind.other || (label?.trim().isNotEmpty ?? false));

  /// The photo the card shows: an anniversary's own, otherwise the first
  /// person's (spec 018).
  String? get shownPhoto =>
      kind == OccasionKind.anniversary ? photoPath : people.first.photoPath;

  Occasion toOccasion() => Occasion(
    id: occasionId,
    kind: kind,
    month: month!,
    day: day!,
    year: year,
    label: kind == OccasionKind.other ? label?.trim() : null,
    photoPath: kind == OccasionKind.anniversary ? photoPath : null,
  );

  /// Keeps what the editor doesn't show, such as notes; a new
  /// second person gets [newColor].
  List<Person> toPeople(
    Map<String, Person> existing, {
    required CardColor newColor,
  }) => [
    for (final (index, draft) in people.indexed)
      (existing[draft.id] ??
              Person(
                id: draft.id,
                name: draft.name,
                color: index == 0 ? color : newColor,
              ))
          .copyWith(
            name: draft.name.trim(),
            photoPath: draft.photoPath,
            contactId: draft.contactId,
            color: index == 0 ? color : existing[draft.id]?.color ?? newColor,
            remindDayBefore: remindDayBefore,
          ),
  ];
}
