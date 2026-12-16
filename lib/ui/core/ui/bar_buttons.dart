import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

bool _ios(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.iOS;

/// A bar button's container: [fill] when given, else the system's
/// secondary fill on iOS and Material's highest surface container, the
/// form's field tone, on Android (D97).
Color _fill(BuildContext context, Color? fill) =>
    fill ??
    (_ios(context)
        ? CupertinoColors.secondarySystemFill.resolveFrom(context)
        : Theme.of(context).colorScheme.surfaceContainerHighest);

const _size = Size.square(AppSizes.barButton);

Icon _symbol(IconData icon, String? label) => Icon(
  icon,
  size: AppSizes.barSymbol,
  fontWeight: FontWeight.w600,
  semanticLabel: label,
);

/// Close or Cancel as the platform's close symbol on a circle (D96, D97).
/// [label] is its spoken name: a tooltip on Android, as Material's icon
/// buttons have.
class BarCloseButton extends StatelessWidget {
  const BarCloseButton({
    required this.label,
    required this.onPressed,
    this.color,
    this.fill,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? color;
  final Color? fill;

  @override
  Widget build(BuildContext context) => BarSymbolButton(
    label: label,
    ios: CupertinoIcons.xmark,
    android: Icons.close,
    onPressed: onPressed,
    color: color,
    fill: fill,
  );
}

/// A bar symbol on a circle, as Close is drawn: Back and Add in a circle's
/// lid (D96, D97).
class BarSymbolButton extends StatelessWidget {
  const BarSymbolButton({
    required this.label,
    required this.ios,
    required this.android,
    required this.onPressed,
    this.color,
    this.fill,
    super.key,
  });

  final String label;
  final IconData ios;
  final IconData android;
  final VoidCallback onPressed;
  final Color? color;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final apple = _ios(context);
    return IconButton.filledTonal(
      onPressed: onPressed,
      tooltip: apple ? null : label,
      style: IconButton.styleFrom(
        fixedSize: _size,
        minimumSize: _size,
        padding: EdgeInsets.zero,
        backgroundColor: _fill(context, fill),
        foregroundColor:
            color ??
            (apple
                ? CupertinoColors.label.resolveFrom(context)
                : Theme.of(context).colorScheme.onSurface),
      ),
      icon: _symbol(apple ? ios : android, apple ? label : null),
    );
  }
}

/// Edit: the word on a capsule on iOS, a tonal icon button on Android
/// (D96, D97).
class BarEditButton extends StatelessWidget {
  const BarEditButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
    this.fill,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    if (_ios(context)) {
      return TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: _size,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          backgroundColor: _fill(context, fill),
          foregroundColor: color,
        ),
        child: Text(label),
      );
    }
    return IconButton.filledTonal(
      onPressed: onPressed,
      tooltip: label,
      style: IconButton.styleFrom(
        fixedSize: _size,
        minimumSize: _size,
        padding: EdgeInsets.zero,
        backgroundColor: _fill(context, fill),
        foregroundColor: color,
      ),
      icon: _symbol(icon, null),
    );
  }
}

/// Save: on iOS the ✓ on a circle in the prominent fill, on Android a
/// filled button with the word (D96, D97). Dimmed, not hidden, while
/// [onPressed] is null.
class BarSaveButton extends StatelessWidget {
  const BarSaveButton({
    required this.label,
    required this.onPressed,
    this.dimmedAlpha = 1,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// The opacity while [onPressed] is null.
  final double dimmedAlpha;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Widget button = _ios(context)
        ? IconButton.filled(
            onPressed: onPressed,
            style: IconButton.styleFrom(
              fixedSize: _size,
              minimumSize: _size,
              padding: EdgeInsets.zero,
              disabledBackgroundColor: scheme.primary,
              disabledForegroundColor: scheme.onPrimary,
            ),
            icon: _symbol(CupertinoIcons.checkmark, label),
          )
        : FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              disabledBackgroundColor: scheme.primary,
              disabledForegroundColor: scheme.onPrimary,
            ),
            child: Text(label),
          );
    return Opacity(opacity: onPressed == null ? dimmedAlpha : 1, child: button);
  }
}
