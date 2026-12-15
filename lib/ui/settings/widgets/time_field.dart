import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/ui/wheel_popup.dart';
import 'package:material_ui/material_ui.dart';

/// The platform's own time picker: iOS's time wheels, Material's dial.
Future<TimeOfDay?> pickTime(BuildContext context, TimeOfDay initial) async {
  if (Theme.of(context).platform != TargetPlatform.iOS) {
    return showTimePicker(context: context, initialTime: initial);
  }
  var chosen = initial;
  return showWheelPopup<TimeOfDay>(
    context,
    chosen: () => chosen,
    wheels: CupertinoDatePicker(
      mode: CupertinoDatePickerMode.time,
      // Only the time is read; the day is any.
      initialDateTime: DateTime(2000, 1, 1, initial.hour, initial.minute),
      use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      onDateTimeChanged: (value) => chosen = TimeOfDay.fromDateTime(value),
    ),
  );
}
