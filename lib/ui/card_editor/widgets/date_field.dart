import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/dates/date_rules.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/wheel_popup.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

typedef PickedDate = ({int month, int day, int? year});

/// The platform's own date picker (D30). Without [withYear] only the month
/// and day are kept, in a leap year so 29 February exists: iOS's two wheels,
/// or on Android a Month and a Day menu, as Material's calendar can't hide
/// its year (D99).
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
  } else if (!withYear) {
    picked = await showDialog<DateTime>(
      context: context,
      builder: (context) => _MonthDayDialog(initial: start),
    );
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
  return showWheelPopup<DateTime>(
    context,
    chosen: () => chosen,
    wheels: withYear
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

/// Android's month and day without a year: two Material menus in a dialog.
class _MonthDayDialog extends StatefulWidget {
  const _MonthDayDialog({required this.initial});

  /// In a leap year.
  final DateTime initial;

  @override
  State<_MonthDayDialog> createState() => _MonthDayDialogState();
}

class _MonthDayDialogState extends State<_MonthDayDialog> {
  late var _month = widget.initial.month;
  late var _day = widget.initial.day;

  int get _year => widget.initial.year;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final names = DateFormat.MMMM(locale);
    final days = DateFormat.d(locale);
    final last = daysInMonth(_year, _month);
    return AlertDialog(
      title: Text(strings.dateField),
      content: Row(
        spacing: AppSpacing.s,
        children: [
          Expanded(
            flex: 3,
            child: DropdownMenu<int>(
              label: Text(strings.monthField),
              initialSelection: _month,
              expandedInsets: EdgeInsets.zero,
              requestFocusOnTap: false,
              onSelected: (month) => setState(() {
                _month = month ?? _month;
                _day = _day.clamp(1, daysInMonth(_year, _month));
              }),
              dropdownMenuEntries: [
                for (var month = 1; month <= 12; month++)
                  DropdownMenuEntry(
                    value: month,
                    label: names.format(DateTime(_year, month)),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: DropdownMenu<int>(
              // A new list when the month changes its length.
              key: ValueKey(last),
              label: Text(strings.dayField),
              initialSelection: _day,
              expandedInsets: EdgeInsets.zero,
              requestFocusOnTap: false,
              menuHeight: AppSizes.pickerHeight,
              onSelected: (day) => setState(() => _day = day ?? _day),
              dropdownMenuEntries: [
                for (var day = 1; day <= last; day++)
                  DropdownMenuEntry(
                    value: day,
                    label: days.format(DateTime(_year, _month, day)),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(material.cancelButtonLabel),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(DateTime(_year, _month, _day)),
          child: Text(material.okButtonLabel),
        ),
      ],
    );
  }
}
