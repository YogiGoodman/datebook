/// A calendar date with no time zone. Arithmetic runs on UTC midnights, so
/// no result depends on the process time zone (C4, FR-002).
final class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day)
    : assert(month >= 1 && month <= 12, 'month must be 1 to 12'),
      assert(day >= 1 && day <= 31, 'day must be 1 to 31');

  factory LocalDate.fromDateTime(DateTime dateTime) =>
      LocalDate(dateTime.year, dateTime.month, dateTime.day);

  final int year;

  final int month;

  final int day;

  LocalDate addDays(int days) =>
      LocalDate.fromDateTime(DateTime.utc(year, month, day + days));

  /// Negative when [other] is earlier.
  int daysUntil(LocalDate other) =>
      other._utcMidnight.difference(_utcMidnight).inDays;

  bool isBefore(LocalDate other) => compareTo(other) < 0;

  bool isAfter(LocalDate other) => compareTo(other) > 0;

  DateTime get _utcMidnight => DateTime.utc(year, month, day);

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '${_pad(year, 4)}-${_pad(month, 2)}-${_pad(day, 2)}';
}

/// A wall-clock time with no time zone. Only the notification service turns
/// one into an instant.
final class LocalDateTime implements Comparable<LocalDateTime> {
  const LocalDateTime(this.date, this.hour, this.minute)
    : assert(hour >= 0 && hour <= 23, 'hour must be 0 to 23'),
      assert(minute >= 0 && minute <= 59, 'minute must be 0 to 59');

  factory LocalDateTime.fromDateTime(DateTime dateTime) => LocalDateTime(
    LocalDate.fromDateTime(dateTime),
    dateTime.hour,
    dateTime.minute,
  );

  final LocalDate date;

  final int hour;

  final int minute;

  bool isBefore(LocalDateTime other) => compareTo(other) < 0;

  bool isAfter(LocalDateTime other) => compareTo(other) > 0;

  @override
  int compareTo(LocalDateTime other) {
    final byDate = date.compareTo(other.date);
    if (byDate != 0) return byDate;
    if (hour != other.hour) return hour.compareTo(other.hour);
    return minute.compareTo(other.minute);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDateTime &&
      other.date == date &&
      other.hour == hour &&
      other.minute == minute;

  @override
  int get hashCode => Object.hash(date, hour, minute);

  @override
  String toString() => '$date ${_pad(hour, 2)}:${_pad(minute, 2)}';
}

String _pad(int value, int width) => value.toString().padLeft(width, '0');
