import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/page_dots.dart';
import 'package:material_ui/material_ui.dart';

/// One choice under the Add button.
typedef AddChoice = ({String label, IconData icon, VoidCallback onPressed});

/// Settings leading, the dots or counter centred, Add trailing (FR-005, D47).
/// A null callback shows its button disabled until that screen's spec.
/// With [addChoices], Add is a pull-down menu instead (spec 010). With
/// [onAllDates] and [onSearch], the calendar button and Search sit before
/// Add (specs 016 and 011).
class BottomBar extends StatelessWidget {
  const BottomBar({
    required this.count,
    required this.index,
    this.onPrevious,
    this.onNext,
    this.onSettings,
    this.onAdd,
    this.addChoices,
    this.onSearch,
    this.onAllDates,
    super.key,
  });

  /// No dots when there are no cards.
  final int count;
  final int index;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onSettings;
  final VoidCallback? onAdd;
  final List<AddChoice>? addChoices;
  final VoidCallback? onSearch;
  final VoidCallback? onAllDates;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final choices = addChoices;
    Widget add(VoidCallback? onPressed) => IconButton(
      tooltip: strings.addButton,
      onPressed: onPressed,
      icon: const Icon(Icons.add),
    );
    final Widget addButton;
    if (choices == null) {
      addButton = add(onAdd);
    } else if (Theme.of(context).platform == TargetPlatform.iOS) {
      addButton = CupertinoMenuAnchor(
        menuChildren: [
          for (final choice in choices)
            CupertinoMenuItem(
              trailing: Icon(choice.icon),
              onPressed: choice.onPressed,
              child: Text(choice.label),
            ),
        ],
        builder: (context, controller, _) => add(
          () => controller.isOpen ? controller.close() : controller.open(),
        ),
      );
    } else {
      addButton = MenuAnchor(
        menuChildren: [
          for (final choice in choices)
            MenuItemButton(
              leadingIcon: Icon(choice.icon),
              onPressed: choice.onPressed,
              child: Text(choice.label),
            ),
        ],
        builder: (context, controller, _) => add(
          () => controller.isOpen ? controller.close() : controller.open(),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      child: Row(
        children: [
          IconButton(
            tooltip: strings.settingsButton,
            onPressed: onSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
          Expanded(
            child: count == 0
                ? const SizedBox(height: AppSizes.dotsHeight)
                : PageDots(
                    count: count,
                    index: index,
                    onPrevious: onPrevious,
                    onNext: onNext,
                  ),
          ),
          if (onAllDates case final allDates?)
            IconButton(
              tooltip: strings.allDatesButton,
              onPressed: allDates,
              icon: Icon(
                Theme.of(context).platform == TargetPlatform.iOS
                    ? CupertinoIcons.calendar
                    : Icons.calendar_month_outlined,
              ),
            ),
          if (onSearch case final search?)
            IconButton(
              tooltip: strings.searchButton,
              onPressed: search,
              icon: const Icon(Icons.search),
            ),
          addButton,
        ],
      ),
    );
  }
}
