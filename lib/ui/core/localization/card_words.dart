import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/formatting.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// A card's words ([card words](../../../../specs/005-coming-up/spec.md#card-words)).
final class CardWords {
  CardWords(this._strings, String dateLocale)
    : _weekday = DateFormat.EEEE(dateLocale),
      _tileMonth = DateFormat.MMM(dateLocale),
      _tileDay = DateFormat.d(dateLocale),
      _fullDate = DateFormat.MMMMEEEEd(dateLocale),
      _monthDay = DateFormat.MMMMd(dateLocale),
      _shortMonthDay = DateFormat.MMMd(dateLocale),
      _monthName = DateFormat.MMMM(dateLocale),
      dayFirst = _dayBeforeMonth(DateFormat.yMd(dateLocale).pattern ?? ''),
      _yearMonth = DateFormat.yMMMM(dateLocale),
      _yearMonthDay = DateFormat.yMMMMd(dateLocale);

  /// Messages in the app's language, dates in the device's region.
  factory CardWords.of(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locales = View.of(context).platformDispatcher.locales;
    return CardWords(strings, dateLocaleFor(locales, strings));
  }

  final AppLocalizations _strings;
  final DateFormat _weekday;
  final DateFormat _tileMonth;
  final DateFormat _tileDay;
  final DateFormat _fullDate;
  final DateFormat _monthDay;
  final DateFormat _shortMonthDay;
  final DateFormat _monthName;

  /// Whether the region writes the day before the month, for reading
  /// numeric dates in CSV files (spec 012).
  final bool dayFirst;

  static bool _dayBeforeMonth(String pattern) {
    final day = pattern.indexOf('d');
    final month = pattern.indexOf('M');
    return day >= 0 && (month < 0 || day < month);
  }

  final DateFormat _yearMonth;
  final DateFormat _yearMonthDay;

  String countdown(int daysAway) => switch (daysAway) {
    0 => _strings.countdownToday,
    1 => _strings.countdownTomorrow,
    _ => _strings.countdownDays(daysAway),
  };

  String names(CardView card) => joinNames(_strings, card.names);

  String meaning(CardView card) => switch ((card.kind, card.count)) {
    (OccasionKind.birthday, final int count) => _strings.meaningBirthdayCount(
      count,
    ),
    (OccasionKind.anniversary, final int count) =>
      _strings.meaningAnniversaryCount(count),
    (OccasionKind.other, _) => card.label ?? '',
    (final kind, _) => _kindName(kind),
  };

  String detail(CardView card) {
    final weekday = _weekday.format(_utc(card.on));
    return _showsCount(card)
        ? _strings.detailWithKind(_kindName(card.kind), weekday)
        : weekday;
  }

  String tileMonth(LocalDate on) => _tileMonth.format(_utc(on)).toUpperCase();

  String tileDay(LocalDate on) => _tileDay.format(_utc(on));

  /// "In 4 days · 9 May", under a search result's name (spec 011).
  String searchLine(CardView card) => _strings.searchResultLine(
    countdown(card.daysAway),
    _monthDay.format(_utc(card.on)),
  );

  /// "Turns 61 · 12 Jan", under a name in All dates (spec 016).
  String allDatesLine(CardView card) {
    final when = _shortMonthDay.format(_utc(card.on));
    final meaning = this.meaning(card);
    return meaning.isEmpty ? when : _strings.allDatesLine(meaning, when);
  }

  /// "Turns 61 · 10 January", under the name in a shared picture (D124).
  String shareLine(CardView card) {
    final when = _monthDay.format(_utc(card.on));
    final meaning = this.meaning(card);
    return meaning.isEmpty ? when : _strings.allDatesLine(meaning, when);
  }

  /// "January", a month's heading in All dates in the current year.
  String monthName(LocalDate first) => _monthName.format(_utc(first));

  /// "January 2028", a month's heading in All dates in another year.
  String yearMonth(LocalDate first) => _yearMonth.format(_utc(first));

  /// Null when the card's people are in no circle (D61).
  String? circleLabel(CardView card) => circlesLabel(card.circles);

  /// "Family", or "Family +2"; null for none.
  String? circlesLabel(List<CircleMark> circles) => switch (circles) {
    [] => null,
    [final only] => only.name,
    [final first, ...final more] => _strings.circleMarkMore(
      first.name,
      more.length,
    ),
  };

  /// What a screen reader says for the card (FR-003).
  String sentence(CardView card) {
    final names = this.names(card);
    final meaning = this.meaning(card);
    final date = _fullDate.format(_utc(card.on));
    final countdown = this.countdown(card.daysAway);
    return switch (circleLabel(card)) {
      null => _strings.cardSentence(names, meaning, date, countdown),
      final circle => _strings.cardSentenceWithCircle(
        names,
        meaning,
        date,
        countdown,
        circle,
      ),
    };
  }

  /// "MJ" for Mum Jones, "M" for Mum, "SL" for Sam and Leah.
  static String initials(List<String> names) {
    String first(String word) => word.characters.first.toUpperCase();
    if (names.length > 1) {
      return names.take(2).where((n) => n.isNotEmpty).map(first).join();
    }
    final words = names.isEmpty
        ? const <String>[]
        : names.single.trim().split(RegExp(r'\s+'));
    return switch (words) {
      [] || [''] => '',
      [final only] => first(only),
      [final head, ..., final last] => first(head) + first(last),
    };
  }

  bool _showsCount(CardView card) =>
      card.count != null &&
      (card.kind == OccasionKind.birthday ||
          card.kind == OccasionKind.anniversary);

  /// A date as the editor shows it: "10 December", or with its year.
  String editorDate(int month, int day, int? year) => year == null
      ? _monthDay.format(DateTime.utc(_leapYear, month, day))
      : _yearMonthDay.format(DateTime.utc(year, month, day));

  /// Any leap year, so 29 February formats without a year.
  static const _leapYear = 2000;

  /// The confirmation before deleting [card] (story 2.3).
  String deleteTitle(CardView card) =>
      _strings.deleteCardTitle(card.kind.name, names(card), card.label ?? '');

  /// The occasion's name; empty for other dates, which show their label.
  String kindName(OccasionKind kind) => _kindName(kind);

  String _kindName(OccasionKind kind) => switch (kind) {
    OccasionKind.birthday => _strings.kindBirthday,
    OccasionKind.anniversary => _strings.kindAnniversary,
    OccasionKind.memorial => _strings.kindMemorial,
    OccasionKind.other => '',
  };

  static DateTime _utc(LocalDate on) => DateTime.utc(on.year, on.month, on.day);
}
