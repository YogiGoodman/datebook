import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'import_preview.freezed.dart';

/// Someone on a preview card. [id], [color], [photo], [notes] and
/// [remindDayBefore] come only from a `.datebook` file; [contactId] only
/// from Contacts.
@freezed
abstract class PreviewPerson with _$PreviewPerson {
  const factory PreviewPerson({
    required String name,
    String? id,
    CardColor? color,

    /// The photo's path inside the file, a key of [ImportPreview.photos].
    String? photo,
    String? notes,
    @Default(false) bool remindDayBefore,
    String? contactId,

    /// Readers that know two cards share a person (one vCard's birthday and
    /// anniversary) give them the same ref; without an id or a ref, people
    /// with the same name are one person.
    String? ref,
  }) = _PreviewPerson;
}

/// One card a source offers (spec 012). [occasionId] is kept from a
/// `.datebook` file, so a re-import updates that card.
@freezed
abstract class PreviewCard with _$PreviewCard {
  const factory PreviewCard({
    required List<PreviewPerson> people,
    required OccasionKind kind,
    required int month,
    required int day,
    int? year,
    String? label,
    String? occasionId,

    /// An anniversary's own photo, by its path in the file (spec 018).
    String? photo,
  }) = _PreviewCard;
}

/// A circle restored from a `.datebook` file; no other source makes one
/// (D49).
@freezed
abstract class PreviewCircle with _$PreviewCircle {
  const factory PreviewCircle({
    required String id,
    required String name,
    required CardColor color,
    required List<String> memberIds,
  }) = _PreviewCircle;
}

/// Why a whole source couldn't be read.
enum ImportProblem { unreadable, newerVersion }

/// What a source offers, and how much of it couldn't be used.
@freezed
abstract class ImportPreview with _$ImportPreview {
  const factory ImportPreview({
    @Default([]) List<PreviewCard> cards,
    @Default([]) List<PreviewCircle> circles,

    /// Photo bytes by their path inside a `.datebook` file.
    @Default({}) Map<String, List<int>> photos,

    /// Entries left out: a date that doesn't exist, a name too long or
    /// empty, an event that isn't yearly and all-day.
    @Default(0) int skipped,
    ImportProblem? problem,

    /// With [ImportProblem.newerVersion]: the Datebook version that wrote
    /// the file, when it says.
    String? appVersion,
  }) = _ImportPreview;

  const ImportPreview._();

  static const unreadable = ImportPreview(problem: ImportProblem.unreadable);
}
