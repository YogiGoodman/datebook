import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/utils/result.dart';

typedef LibraryCounts = ({int people, int occasions, int circles});

/// A circle an import restores, with the people to add to it.
typedef CircleImport = ({Circle circle, List<String> memberIds});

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

  /// Writes the people, the occasion and its links in the given order, adds
  /// every person to [joinCircles] and takes them out of [leaveCircles], in
  /// one transaction.
  Future<Result<void>> saveCard(
    Occasion occasion,
    List<Person> people, {
    Set<String> joinCircles = const {},
    Set<String> leaveCircles = const {},
  });

  /// Writes every card, overwriting any with the same occasion id, then
  /// the [circles] and their members, in one transaction (spec 012 story
  /// 1.3). The caller has validated the dates.
  Future<Result<void>> importCards(
    List<OccasionCard> cards, {
    List<CircleImport> circles = const [],
  });

  Future<Result<void>> savePerson(Person person);

  /// The card's own photo, if it had one, for its file to be deleted.
  Future<Result<String?>> deleteOccasion(String occasionId);

  /// Also deletes occasions left with nobody.
  Future<Result<void>> deletePerson(String personId);
}
