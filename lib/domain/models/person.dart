import 'package:datebook/domain/models/card_color.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'person.freezed.dart';

@freezed
abstract class Person with _$Person {
  const factory Person({
    required String id,
    required String name,
    required CardColor color,
    String? photoPath,
    String? notes,
    @Default(false) bool remindDayBefore,

    /// The contact this person was imported from, for Call and Message on
    /// the day; it stays on this device (spec 012 FR-005).
    String? contactId,
  }) = _Person;

  /// The longest name, in characters as people read them (FR-005, D85).
  static const maxNameLength = 100;
}
