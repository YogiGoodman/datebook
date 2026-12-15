import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/page_dots.dart';
import 'package:material_ui/material_ui.dart';

/// Settings leading, the dots or counter centred, Add trailing (FR-005, D47).
/// A null callback shows its button disabled until that screen's spec.
class BottomBar extends StatelessWidget {
  const BottomBar({
    required this.count,
    required this.index,
    this.onPrevious,
    this.onNext,
    this.onSettings,
    this.onAdd,
    super.key,
  });

  /// No dots when there are no cards.
  final int count;
  final int index;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onSettings;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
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
          IconButton(
            tooltip: strings.addButton,
            onPressed: onAdd,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
