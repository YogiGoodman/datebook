import 'package:datebook/domain/models/card_color.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'circle.freezed.dart';

@freezed
abstract class Circle with _$Circle {
  const factory Circle({
    required String id,
    required String name,
    required CardColor color,
    required int position,
  }) = _Circle;
}
