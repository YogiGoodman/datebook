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
/// [onAllDates] and [onSearch], the All dates toggle and Search sit before
/// Add (specs 016 and 011); while [allDates] is on, the middle says how many
/// dates there are (D121).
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
    this.allDates = false,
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
  final bool allDates;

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
                : allDates
                ? Text(
                    strings.allDatesMonthCount(count),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge,
                  )
                : PageDots(
                    count: count,
                    index: index,
                    onPrevious: onPrevious,
                    onNext: onNext,
                  ),
          ),
          if (onAllDates case final toggle?)
            IconButton(
              tooltip: allDates ? strings.cardsButton : strings.allDatesButton,
              isSelected: allDates,
              onPressed: toggle,
              style: allDates
                  ? IconButton.styleFrom(
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                    )
                  : null,
              icon: const Icon(Icons.event_note_outlined),
              selectedIcon: const Icon(Icons.view_day_outlined),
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
