import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'occasion_card.freezed.dart';

/// One occasion with its people in display order, shown as one card (D70).
@freezed
abstract class OccasionCard with _$OccasionCard {
  const factory OccasionCard({
    required Occasion occasion,
    required List<Person> people,
  }) = _OccasionCard;

  const OccasionCard._();

  bool get remindDayBefore => people.any((person) => person.remindDayBefore);
}
