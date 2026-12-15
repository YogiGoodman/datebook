import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/dates/date_rules.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

typedef PickedDate = ({int month, int day, int? year});

/// The platform's own date picker (D30). Without [withYear] only the month
/// and day are kept; Android then shows a leap year so 29 February exists.
Future<PickedDate?> pickDate(
  BuildContext context, {
  required LocalDate today,
  required bool withYear,
  int? month,
  int? day,
  int? year,
}) async {
  final shownYear = withYear ? (year ?? today.year) : _nextLeapYear(today.year);
  final initialMonth = month ?? today.month;
  final initialDay = (day ?? today.day).clamp(
    1,
    daysInMonth(shownYear, initialMonth),
  );
  final initial = DateTime(shownYear, initialMonth, initialDay);
  final first = withYear ? DateTime(earliestYear) : DateTime(shownYear);
  final last = withYear
      ? DateTime(today.year, today.month, today.day)
      : DateTime(shownYear, 12, 31);
  final start = initial.isAfter(last) ? last : initial;

  final DateTime? picked;
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    picked = await _cupertino(context, start, first, last, withYear: withYear);
  } else {
    picked = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: first,
      lastDate: last,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
  }
  if (picked == null) return null;
  return (
    month: picked.month,
    day: picked.day,
    year: withYear ? picked.year : null,
  );
}

int _nextLeapYear(int from) {
  var year = from;
  while (!isLeapYear(year)) {
    year++;
  }
  return year;
}

Future<DateTime?> _cupertino(
  BuildContext context,
  DateTime initial,
  DateTime first,
  DateTime last, {
  required bool withYear,
}) {
  var chosen = initial;
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (context) => Container(
      height: AppSizes.pickerHeight,
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: CupertinoButton(
                onPressed: () => Navigator.of(context).pop(chosen),
                child: Text(AppLocalizations.of(context).doneButton),
              ),
            ),
            Expanded(
              child: withYear
                  ? CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: initial,
                      minimumDate: first,
                      maximumDate: last,
                      onDateTimeChanged: (value) => chosen = value,
                    )
                  : _MonthDayWheels(
                      initial: initial,
                      onChanged: (value) => chosen = value,
                    ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// iOS has no month-and-day mode, so two system wheels in a leap year.
class _MonthDayWheels extends StatefulWidget {
  const _MonthDayWheels({required this.initial, required this.onChanged});

  final DateTime initial;
  final ValueChanged<DateTime> onChanged;

  @override
  State<_MonthDayWheels> createState() => _MonthDayWheelsState();
}

class _MonthDayWheelsState extends State<_MonthDayWheels> {
  late var _month = widget.initial.month;
  late var _day = widget.initial.day;
  late final _months = FixedExtentScrollController(initialItem: _month - 1);
  late final _days = FixedExtentScrollController(initialItem: _day - 1);

  @override
  void dispose() {
    _months.dispose();
    _days.dispose();
    super.dispose();
  }

  void _set({int? month, int? day}) {
    final year = widget.initial.year;
    setState(() {
      _month = month ?? _month;
      _day = (day ?? _day).clamp(1, daysInMonth(year, _month));
    });
    widget.onChanged(DateTime(year, _month, _day));
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final names = DateFormat.MMMM(locale);
    final days = DateFormat.d(locale);
    final year = widget.initial.year;
    return Row(
      children: [
        Expanded(
          child: CupertinoPicker(
            itemExtent: AppSizes.wheelItem,
            scrollController: _months,
            onSelectedItemChanged: (index) => _set(month: index + 1),
            children: [
              for (var month = 1; month <= 12; month++)
                Center(child: Text(names.format(DateTime(year, month)))),
            ],
          ),
        ),
        Expanded(
          child: CupertinoPicker(
            itemExtent: AppSizes.wheelItem,
            scrollController: _days,
            onSelectedItemChanged: (index) => _set(day: index + 1),
            children: [
              for (var day = 1; day <= daysInMonth(year, _month); day++)
                Center(child: Text(days.format(DateTime(year, _month, day)))),
            ],
          ),
        ),
      ],
    );
  }
}
