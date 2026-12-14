import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/reminders/reminder.dart';
import 'package:datebook/domain/reminders/reminder_copy.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Messages come from [AppLocalizations]; dates use [dateLocale], the
/// device's own region, so en-GB reads "10 January" and en-US "January 10".
final class ReminderCopyL10n implements ReminderCopy {
  ReminderCopyL10n(this._strings, String dateLocale)
    : _dayMonth = DateFormat.MMMMd(dateLocale),
      _month = DateFormat.MMMM(dateLocale);

  /// Reads the device locales at the moment of booking (A18).
  static Future<ReminderCopyL10n> forLocales(List<Locale> deviceLocales) async {
    await initializeDateFormatting();
    final strings = lookupAppLocalizations(
      basicLocaleListResolution(
        deviceLocales,
        AppLocalizations.supportedLocales,
      ),
    );
    final dateLocale = Intl.verifiedLocale(
      deviceLocales.isEmpty ? null : deviceLocales.first.toLanguageTag(),
      DateFormat.localeExists,
      onFailure: (_) => strings.localeName,
    );
    return ReminderCopyL10n(strings, dateLocale ?? strings.localeName);
  }

  final AppLocalizations _strings;
  final DateFormat _dayMonth;
  final DateFormat _month;

  @override
  String digestTitle(int year, int month) =>
      _month.format(DateTime.utc(year, month));

  @override
  String digestBody(List<ReminderLine> lines, {required bool isLastDigest}) {
    final text = lines.map(_digestLine).toList(growable: false);
    final body = switch (text) {
      [final a] => _strings.digestJoinOne(a),
      [final a, final b] => _strings.digestJoinTwo(a, b),
      [final a, final b, final c] => _strings.digestJoinThree(a, b, c),
      [final a, final b, ...] => _strings.digestJoinMore(a, b, text.length - 2),
      [] => '',
    };
    return isLastDigest ? '$body ${_strings.digestKeepGoing}' : body;
  }

  @override
  String nudgeTitle() => _strings.nudgeTitle;

  @override
  String nudgeBody(ReminderLine line) {
    final names = _names(line.names);
    final label = line.label ?? '';
    return switch ((line.kind, line.count)) {
      (OccasionKind.birthday, final int count) => _strings.nudgeBirthdayCount(
        names,
        count,
      ),
      (OccasionKind.birthday, null) => _strings.nudgeBirthday(names),
      (OccasionKind.anniversary, final int count) =>
        _strings.nudgeAnniversaryCount(names, count),
      (OccasionKind.anniversary, null) => _strings.nudgeAnniversary(names),
      (OccasionKind.memorial, _) => _strings.nudgeMemorial(names),
      (OccasionKind.other, _) => _strings.nudgeOther(names, label),
    };
  }

  @override
  String channelName() => _strings.notificationChannelName;

  String _digestLine(ReminderLine line) {
    final names = _names(line.names);
    final on = line.on;
    final date = _dayMonth.format(DateTime.utc(on.year, on.month, on.day));
    final label = line.label ?? '';
    return switch ((line.kind, line.count)) {
      (OccasionKind.birthday, final int count) =>
        _strings.digestLineBirthdayCount(names, count, date),
      (OccasionKind.birthday, null) => _strings.digestLineBirthday(names, date),
      (OccasionKind.anniversary, final int count) =>
        _strings.digestLineAnniversaryCount(names, count, date),
      (OccasionKind.anniversary, null) => _strings.digestLineAnniversary(
        names,
        date,
      ),
      (OccasionKind.memorial, _) => _strings.digestLineMemorial(names, date),
      (OccasionKind.other, _) => _strings.digestLineOther(names, label, date),
    };
  }

  String _names(List<String> names) => switch (names) {
    [final only] => only,
    [final a, final b] => _strings.namesTwo(a, b),
    [...final rest, final last] => _strings.namesMany(rest.join(', '), last),
    [] => '',
  };
}
