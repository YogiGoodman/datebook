import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:material_ui/material_ui.dart';

enum HomeSegment { comingUp, circles }

/// Coming up | Circles: Cupertino on Apple platforms, Material elsewhere
/// (D59, D75). Tapping the selected segment calls [onReselect] (D66).
class SegmentedSwitch extends StatelessWidget {
  const SegmentedSwitch({
    required this.selected,
    this.onSelected,
    this.onReselect,
    this.circlesEnabled = false,
    super.key,
  });

  final HomeSegment selected;
  final ValueChanged<HomeSegment>? onSelected;
  final VoidCallback? onReselect;

  /// Off until spec 010 builds Circles.
  final bool circlesEnabled;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final labels = {
      HomeSegment.comingUp: strings.comingUpTab,
      HomeSegment.circles: strings.circlesTab,
    };
    final apple = switch (theme.platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };

    final control = apple
        ? CupertinoSlidingSegmentedControl<HomeSegment>(
            groupValue: selected,
            backgroundColor: Color.lerp(
              theme.scaffoldBackgroundColor,
              theme.colorScheme.onSurface,
              AppColors.segmentTrackAlpha,
            )!,
            thumbColor: theme.scaffoldBackgroundColor,
            disabledChildren: {if (!circlesEnabled) HomeSegment.circles},
            onValueChanged: (value) {
              if (value != null && value != selected) onSelected?.call(value);
            },
            children: {
              for (final MapEntry(:key, :value) in labels.entries)
                key: Text(value),
            },
          )
        : SegmentedButton<HomeSegment>(
            showSelectedIcon: false,
            selected: {selected},
            onSelectionChanged: (values) => onSelected?.call(values.single),
            segments: [
              for (final MapEntry(:key, :value) in labels.entries)
                ButtonSegment(
                  value: key,
                  label: Text(value),
                  enabled: key != HomeSegment.circles || circlesEnabled,
                ),
            ],
          );

    return Listener(
      onPointerUp: (event) {
        final box = context.findRenderObject()! as RenderBox;
        final local = box.globalToLocal(event.position);
        final onSelectedHalf = switch (selected) {
          HomeSegment.comingUp => local.dx < box.size.width / 2,
          HomeSegment.circles => local.dx >= box.size.width / 2,
        };
        if (onSelectedHalf && box.size.contains(local)) onReselect?.call();
      },
      child: control,
    );
  }
}
