import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/ids.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';

Person aPerson({
  String? id,
  String name = 'Mum',
  CardColor color = CardColor.peach,
  bool remindDayBefore = false,
}) => Person(
  id: id ?? newId(),
  name: name,
  color: color,
  remindDayBefore: remindDayBefore,
);

Occasion anOccasion({
  String? id,
  OccasionKind kind = OccasionKind.birthday,
  int month = 12,
  int day = 10,
  int? year = 1966,
  String? label,
}) => Occasion(
  id: id ?? newId(),
  kind: kind,
  month: month,
  day: day,
  year: year,
  label: label,
);

Circle aCircle({
  String? id,
  String name = 'Family',
  CardColor color = CardColor.sage,
  int position = 0,
}) => Circle(id: id ?? newId(), name: name, color: color, position: position);
