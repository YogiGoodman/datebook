import 'package:freezed_annotation/freezed_annotation.dart';

part 'occasion.freezed.dart';

/// `memorial` is shown as "In memory" and never shows a count (D70).
enum OccasionKind { birthday, anniversary, memorial, other }

@freezed
abstract class Occasion with _$Occasion {
  const factory Occasion({
    required String id,
    required OccasionKind kind,
    required int month,
    required int day,
    int? year,
    String? label,

    /// An anniversary's own photo, by file name (spec 018).
    String? photoPath,
  }) = _Occasion;
}
