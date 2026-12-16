import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'circle_view.freezed.dart';

/// One member's face in a circle's folder.
@freezed
abstract class CircleFace with _$CircleFace {
  const factory CircleFace({
    required String initials,
    required CardColor color,

    /// The photo's absolute path.
    String? photo,
  }) = _CircleFace;
}

/// One circle card's facts (spec 010 FR-001).
@freezed
abstract class CircleView with _$CircleView {
  const factory CircleView({
    required String id,
    required String name,
    required CardColor color,
    required int count,

    /// Up to four members, soonest date first.
    required List<CircleFace> faces,

    /// The soonest card with a member on it, and how far away it is (D107).
    @Default([]) List<String> nextNames,
    int? nextDays,
    OccasionKind? nextKind,
    String? nextLabel,
  }) = _CircleView;
}
