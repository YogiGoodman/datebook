/// A calendar date with no time and no time zone (C4).
///
/// Birthdays are calendar dates, not instants, so the date engine never does
/// arithmetic on local [DateTime] values. All arithmetic goes through UTC
/// midnights, which have no daylight saving and no skipped days, so results
/// are the same whatever the process time zone is (FR-001, FR-002).
final class LocalDate implements Comparable<LocalDate> {
  /// The date [year]-[month]-[day]. The caller passes a real date.
  const LocalDate(this.year, this.month, this.day)
    : assert(month >= 1 && month <= 12, 'month must be 1 to 12'),
      assert(day >= 1 && day <= 31, 'day must be 1 to 31');

  /// The calendar date of [dateTime], ignoring its time and zone.
  ///
  /// Today is `LocalDate.fromDateTime(clock.now())`.
  factory LocalDate.fromDateTime(DateTime dateTime) =>
      LocalDate(dateTime.year, dateTime.month, dateTime.day);

  /// The year, such as 2026.
  final int year;

  /// The month, 1 to 12.
  final int month;

  /// The day of the month, 1 to 31.
  final int day;

  /// This date moved by [days] calendar days; [days] may be negative.
  LocalDate addDays(int days) =>
      LocalDate.fromDateTime(DateTime.utc(year, month, day + days));

  /// Whole calendar days from this date to [other], negative when [other]
  /// is earlier.
  int daysUntil(LocalDate other) =>
      other._utcMidnight.difference(_utcMidnight).inDays;

  /// Whether this date is earlier than [other].
  bool isBefore(LocalDate other) => compareTo(other) < 0;

  /// Whether this date is later than [other].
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

  /// The date as `YYYY-MM-DD`, for logs and test output only.
  @override
  String toString() => '${_pad(year, 4)}-${_pad(month, 2)}-${_pad(day, 2)}';
}

/// A wall-clock time on a [LocalDate], still with no time zone.
///
/// Reminders are planned in wall-clock time. Only the notification service
/// turns one into an instant, in the device's zone at booking time (rule 4 of
/// the date and time guide).
final class LocalDateTime implements Comparable<LocalDateTime> {
  /// [hour]:[minute] on [date].
  const LocalDateTime(this.date, this.hour, this.minute)
    : assert(hour >= 0 && hour <= 23, 'hour must be 0 to 23'),
      assert(minute >= 0 && minute <= 59, 'minute must be 0 to 59');

  /// The wall-clock date, hour and minute of [dateTime], ignoring seconds.
  factory LocalDateTime.fromDateTime(DateTime dateTime) => LocalDateTime(
    LocalDate.fromDateTime(dateTime),
    dateTime.hour,
    dateTime.minute,
  );

  /// The calendar date.
  final LocalDate date;

  /// The hour, 0 to 23.
  final int hour;

  /// The minute, 0 to 59.
  final int minute;

  /// Whether this time is earlier than [other].
  bool isBefore(LocalDateTime other) => compareTo(other) < 0;

  /// Whether this time is later than [other].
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

  /// The time as `YYYY-MM-DD HH:mm`, for logs and test output only.
  @override
  String toString() => '$date ${_pad(hour, 2)}:${_pad(minute, 2)}';
}

String _pad(int value, int width) => value.toString().padLeft(width, '0');
