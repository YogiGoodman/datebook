import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// One item of a hold menu.
typedef HoldItem<A> = ({
  A value,
  String label,
  IconData icon,
  bool enabled,
  bool destructive,
});

/// Wraps a card so a long press shows the platform's hold menu: the system
/// context menu on iOS, a Material menu at the finger elsewhere.
class HoldMenu<A> extends StatefulWidget {
  const HoldMenu({
    required this.items,
    required this.onSelected,
    required this.builder,
    super.key,
  });

  final List<HoldItem<A>> items;
  final ValueChanged<A> onSelected;

  /// [lifted] is true while the iOS preview is up, so an invisible page can
  /// draw its card for the preview.
  final Widget Function(BuildContext context, {required bool lifted}) builder;

  @override
  State<HoldMenu<A>> createState() => _HoldMenuState<A>();
}

class _HoldMenuState<A> extends State<HoldMenu<A>> {
  final _menu = MenuController();
  Size? _restSize;
  var _open = false;

  /// Acts once the menu has fully closed, so a confirmation never opens
  /// over the closing menu.
  void _choose(BuildContext menuContext, A action) {
    final menu = ModalRoute.of(menuContext);
    Navigator.of(menuContext).pop();
    unawaited(
      (menu?.completed ?? Future<void>.value()).then((_) {
        if (mounted) widget.onSelected(action);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.platform == TargetPlatform.iOS) {
      final menu = CupertinoContextMenu.builder(
        actions: [
          for (final item in widget.items)
            Builder(
              builder: (menuContext) => CupertinoContextMenuAction(
                isDestructiveAction: item.destructive,
                trailingIcon: item.icon,
                onPressed: item.enabled
                    ? () => _choose(menuContext, item.value)
                    : null,
                child: Semantics(
                  enabled: item.enabled,
                  child: Text(
                    item.label,
                    style: item.enabled
                        ? null
                        : TextStyle(color: theme.disabledColor),
                  ),
                ),
              ),
            ),
        ],
        builder: (context, animation) => AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            // The lifted card draws in the menu's overlay, outside any
            // Material, so it needs one for its text styles.
            final child = Material(
              type: MaterialType.transparency,
              child: widget.builder(context, lifted: animation.value > 0),
            );
            final rest = _restSize;
            if (animation.value < CupertinoContextMenu.animationOpensAt ||
                rest == null) {
              return child;
            }
            // A full card leaves the menu no room, so the open preview is
            // scaled down to fit.
            final most =
                MediaQuery.sizeOf(context).height *
                AppSizes.menuPreviewFraction;
            final scale = (most / rest.height).clamp(0.0, 1.0);
            return SizedBox.fromSize(
              size: rest * scale,
              child: FittedBox(
                child: SizedBox.fromSize(size: rest, child: child),
              ),
            );
          },
        ),
      );
      return LayoutBuilder(
        builder: (context, box) {
          _restSize = box.biggest.isFinite ? box.biggest : null;
          return menu;
        },
      );
    }
    return MenuAnchor(
      controller: _menu,
      consumeOutsideTap: true,
      onOpen: () => setState(() => _open = true),
      onClose: () => setState(() => _open = false),
      menuChildren: [
        for (final item in widget.items)
          MenuItemButton(
            leadingIcon: Icon(item.icon),
            style: item.destructive
                ? MenuItemButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    iconColor: theme.colorScheme.error,
                  )
                : null,
            onPressed: item.enabled
                ? () => widget.onSelected(item.value)
                : null,
            child: Text(item.label),
          ),
      ],
      child: GestureDetector(
        excludeFromSemantics: true,
        onLongPressStart: (details) {
          unawaited(Feedback.forLongPress(context));
          _menu.open(position: details.localPosition);
        },
        child: Stack(
          children: [
            widget.builder(context, lifted: false),
            // A tap on the card under an open menu only closes the menu,
            // as a tap anywhere else does (M3 menus).
            if (_open)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: _menu.close,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
