import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/dates/date_rules.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/wheel_popup.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

typedef PickedDate = ({int month, int day, int? year});

/// The platform's own date picker (D30). Without [withYear] only the month
/// and day are kept, in a leap year so 29 February exists: iOS's two wheels,
/// or Android's Month and Day wheels, as Material's calendar can't hide its
/// year (D99).
Future<PickedDate?> pickDate(
  BuildContext context, {
  required LocalDate today,
  required bool withYear,
  int? month,
  int? day,
  int? year,
}) async {
  final initialMonth = month ?? today.month;
  final shownYear = withYear
      ? (year ?? _latestYear(today, initialMonth, day ?? today.day))
      : _nextLeapYear(today.year);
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

/// The latest year up to today with this month and day, so turning the year
/// on keeps the date already picked instead of jumping to today.
int _latestYear(LocalDate today, int month, int day) {
  var year = today.year;
  if (month > today.month || (month == today.month && day > today.day)) {
    year--;
  }
  while (day > daysInMonth(year, month)) {
    year--;
  }
  return year;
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

/// Android's month and day without a year: a Month and a Day wheel in a
/// dialog, as Android's own Contacts picks a birthday (D99).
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
  late final _months = FixedExtentScrollController(initialItem: _month - 1);
  late final _days = FixedExtentScrollController(initialItem: _day - 1);

  int get _year => widget.initial.year;

  @override
  void dispose() {
    _months.dispose();
    _days.dispose();
    super.dispose();
  }

  void _setMonth(int month) {
    final last = daysInMonth(_year, month);
    setState(() {
      _month = month;
      _day = _day.clamp(1, last);
    });
    // A shorter month moves the day wheel onto its last day.
    if (_days.hasClients && _days.selectedItem > last - 1) {
      _days.jumpToItem(last - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final names = DateFormat.MMMM(locale);
    final days = DateFormat.d(locale);
    return AlertDialog(
      title: Text(strings.dateField),
      content: SizedBox(
        width: AppSizes.materialWheelDialogWidth,
        height: AppSizes.minTarget * AppSizes.materialWheelRows,
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: _MaterialWheel(
                label: strings.monthField,
                controller: _months,
                count: 12,
                text: (index) => names.format(DateTime(_year, index + 1)),
                selected: _month - 1,
                onChanged: (index) => _setMonth(index + 1),
              ),
            ),
            Expanded(
              flex: 2,
              child: _MaterialWheel(
                label: strings.dayField,
                controller: _days,
                count: daysInMonth(_year, _month),
                text: (index) =>
                    days.format(DateTime(_year, _month, index + 1)),
                selected: _day - 1,
                onChanged: (index) => setState(() => _day = index + 1),
              ),
            ),
          ],
        ),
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

/// One Material wheel: the chosen row between two lines and in the main
/// text colour, the rest fading, as Android's NumberPicker.
class _MaterialWheel extends StatelessWidget {
  const _MaterialWheel({
    required this.label,
    required this.controller,
    required this.count,
    required this.text,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final FixedExtentScrollController controller;
  final int count;
  final String Function(int index) text;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final line = Divider(
      height: AppSizes.hairline,
      thickness: AppSizes.hairline,
      color: colors.outlineVariant,
    );
    return Semantics(
      label: label,
      value: text(selected),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ListWheelScrollView.useDelegate(
            controller: controller,
            itemExtent: AppSizes.minTarget,
            diameterRatio: AppSizes.materialWheelDiameter,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (index) {
              unawaited(AppHaptics.selection());
              onChanged(index);
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: count,
              builder: (context, index) => Center(
                child: Text(
                  text(index),
                  style: index == selected
                      ? theme.textTheme.titleLarge!.copyWith(
                          color: colors.onSurface,
                        )
                      : theme.textTheme.titleMedium!.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: SizedBox(
              height: AppSizes.minTarget,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [line, line],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
