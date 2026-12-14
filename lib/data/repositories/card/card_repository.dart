import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/utils/result.dart';

typedef LibraryCounts = ({int people, int occasions, int circles});

/// The [Err] from [CardRepository.saveCard] for a date that fails
/// `validateYearlyDate`.
final class InvalidOccasion implements Exception {
  const InvalidOccasion(this.reason);

  final InvalidDateReason reason;

  @override
  String toString() => 'InvalidOccasion($reason)';
}

abstract interface class CardRepository {
  /// Ordered by month, day and occasion id, with people in card order.
  Stream<List<OccasionCard>> watchCards();

  Future<List<OccasionCard>> loadCards();

  Stream<LibraryCounts> watchCounts();

  /// Writes the people, the occasion, its links in the given order and, with
  /// [circleId], a circle membership for each person, in one transaction.
  Future<Result<void>> saveCard(
    Occasion occasion,
    List<Person> people, {
    String? circleId,
  });

  Future<Result<void>> savePerson(Person person);

  Future<Result<void>> deleteOccasion(String occasionId);

  /// Also deletes occasions left with nobody.
  Future<Result<void>> deletePerson(String personId);
}
