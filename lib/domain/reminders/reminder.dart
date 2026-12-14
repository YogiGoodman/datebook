import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder.freezed.dart';

enum ReminderKind { digest, dayBefore }

/// One card's entry in a digest or nudge, before it is put into words.
@freezed
abstract class ReminderLine with _$ReminderLine {
  const factory ReminderLine({
    required OccasionKind kind,
    required List<String> names,
    required LocalDate on,
    int? count,
    String? label,
  }) = _ReminderLine;
}

@freezed
abstract class PlannedReminder with _$PlannedReminder {
  const factory PlannedReminder({
    required ReminderKind kind,
    required String key,
    required int notificationId,
    required LocalDateTime fireAt,
    required int year,
    required int month,
    required List<ReminderLine> lines,
    required bool isLastDigest,
    required String route,
  }) = _PlannedReminder;
}

/// A reminder with its words, ready to book.
@freezed
abstract class Reminder with _$Reminder {
  const factory Reminder({
    required int notificationId,
    required LocalDateTime fireAt,
    required String title,
    required String body,
    required String route,
  }) = _Reminder;
}
