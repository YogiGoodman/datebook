import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/config/dependencies.dart';
import 'package:datebook/domain/contract/calendar_reader.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/pick_sheet.dart';
import 'package:datebook/ui/import/view_models/import_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Import from Calendar's first step: the device's calendars, each switched
/// off until chosen (spec 012 story 3). Show dates reads the chosen ones
/// and opens their preview in this sheet's place.
class CalendarPickSheet extends ConsumerStatefulWidget {
  const CalendarPickSheet({required this.calendars, super.key});

  final List<DeviceCalendarEntry> calendars;

  @override
  ConsumerState<CalendarPickSheet> createState() => _CalendarPickSheetState();
}

class _CalendarPickSheetState extends ConsumerState<CalendarPickSheet> {
  final _chosen = <String>{};
  var _reading = false;

  Future<void> _show() async {
    setState(() => _reading = true);
    final today = await ref.read(todayProvider.future);
    final events = await ref.read(calendarServiceProvider).yearlyEvents([
      for (final c in widget.calendars)
        if (_chosen.contains(c.id)) c.id,
    ], from: today);
    if (!mounted) return;
    context.pushReplacement(
      Routes.importPreview,
      extra: (
        source: ImportSource.calendar,
        preview: readCalendarEvents(events, today: today),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return CupertinoUserInterfaceLevel(
      data: CupertinoUserInterfaceLevelData.elevated,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: FormColors.sheet(context),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PickTopBar(
                  title: strings.calendarPickTitle,
                  selectLabel: null,
                  onSelect: () {},
                ),
                Expanded(
                  child: widget.calendars.isEmpty
                      ? PickMessage(text: strings.calendarNone)
                      : ListView(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.m,
                                AppSpacing.s,
                                AppSpacing.m,
                                AppSpacing.s,
                              ),
                              child: Text(
                                strings.calendarPickLine,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: FormColors.secondary(context),
                                ),
                              ),
                            ),
                            FieldGroup(
                              children: [
                                for (final calendar in widget.calendars)
                                  SwitchRow(
                                    title: calendar.name,
                                    value: _chosen.contains(calendar.id),
                                    onChanged: _reading
                                        ? null
                                        : (on) => setState(
                                            () => on
                                                ? _chosen.add(calendar.id)
                                                : _chosen.remove(calendar.id),
                                          ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                ),
                if (widget.calendars.isNotEmpty)
                  PickBottomBar(
                    status: strings.calendarPickCount(_chosen.length),
                    action: strings.calendarPickButton,
                    onPressed: _chosen.isEmpty || _reading
                        ? null
                        : () => unawaited(_show()),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
