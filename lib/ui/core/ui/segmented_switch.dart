import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum HomeSegment { comingUp, circles }

/// Coming up | Circles: Cupertino on Apple platforms, Material elsewhere,
/// each in the platform's own colours so the selection stands out (D59, D75,
/// D105). Tapping the selected segment calls [onReselect] (D66).
class SegmentedSwitch extends StatelessWidget {
  const SegmentedSwitch({
    required this.selected,
    this.onSelected,
    this.onReselect,
    super.key,
  });

  final HomeSegment selected;
  final ValueChanged<HomeSegment>? onSelected;
  final VoidCallback? onReselect;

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
                ButtonSegment(value: key, label: Text(value)),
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
