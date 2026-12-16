import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/utils/result.dart';

abstract interface class CircleRepository {
  /// Ordered by position.
  Stream<List<Circle>> watchCircles();

  /// Person id to that person's circles, ordered by position. People in no
  /// circle are absent.
  Stream<Map<String, List<Circle>>> watchCirclesByPerson();

  /// Ordered by position in the circle.
  Stream<List<String>> watchMemberIds(String circleId);

  Future<Result<void>> createCircle(Circle circle, List<String> memberIds);

  /// Replaces the members with [personIds], in that order.
  Future<Result<void>> setMembers(String circleId, List<String> personIds);

  /// Does nothing if the person is already a member.
  Future<Result<void>> addToCircle(String personId, String circleId);

  /// Does nothing if the person isn't a member; keeps the person and cards.
  Future<Result<void>> removeFromCircle(String personId, String circleId);

  /// Renames and recolours the circle and replaces its members with
  /// [personIds], in one write; the circle keeps its place.
  Future<Result<void>> updateCircle(
    String circleId, {
    required String name,
    required CardColor color,
    required List<String> personIds,
  });

  /// Keeps the circle's people and their cards.
  Future<Result<void>> deleteCircle(String circleId);
}
