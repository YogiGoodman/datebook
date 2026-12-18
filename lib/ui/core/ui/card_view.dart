import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'card_view.freezed.dart';

@freezed
abstract class CircleMark with _$CircleMark {
  const factory CircleMark({
    required String id,
    required String name,
    required CardColor color,
  }) = _CircleMark;
}

/// A person on today's card and the number Contacts has for them.
typedef DayPhone = ({String name, String number});

/// One card's facts; `CardWords` puts them into words.
@freezed
abstract class CardView with _$CardView {
  const factory CardView({
    required String occasionId,
    required OccasionKind kind,
    required List<String> names,
    required CardColor color,
    required LocalDate on,
    required int daysAway,
    required List<CircleMark> circles,
    int? count,
    String? label,

    /// The photo's absolute path: an anniversary's own, or the person's on a
    /// card for one (spec 018).
    String? photo,
  }) = _CardView;

  /// The circles of all the card's people, each once, in circle order.
  factory CardView.from(
    Upcoming entry,
    Map<String, List<Circle>> circlesByPerson, {
    String? photosDirectory,
  }) {
    final Upcoming(:card, :on, :daysAway, :count) = entry;
    final circles = <String, Circle>{
      for (final person in card.people)
        for (final circle in circlesByPerson[person.id] ?? const <Circle>[])
          circle.id: circle,
    }.values.toList()..sort((a, b) => a.position.compareTo(b.position));
    return CardView(
      occasionId: card.occasion.id,
      kind: card.occasion.kind,
      names: [for (final person in card.people) person.name],
      color: card.people.first.color,
      on: on,
      daysAway: daysAway,
      circles: [
        for (final circle in circles)
          CircleMark(id: circle.id, name: circle.name, color: circle.color),
      ],
      count: count,
      label: card.occasion.label,
      photo: switch ((_photoOf(card), photosDirectory)) {
        (final name?, final folder?) => '$folder/$name',
        _ => null,
      },
    );
  }

  /// An anniversary's own photo, never a partner's (spec 018 FR-003).
  static String? _photoOf(OccasionCard card) => switch (card) {
    OccasionCard(occasion: Occasion(kind: OccasionKind.anniversary)) =>
      card.occasion.photoPath,
    OccasionCard(people: [Person(:final photoPath)]) => photoPath,
    _ => null,
  };
}
