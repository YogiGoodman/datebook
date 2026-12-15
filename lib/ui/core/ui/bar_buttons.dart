import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

bool _ios(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.iOS;

/// Close or Cancel as the platform's close symbol (D96). [label] is its
/// spoken name: a tooltip on Android, as Material's icon buttons have.
class BarCloseButton extends StatelessWidget {
  const BarCloseButton({
    required this.label,
    required this.onPressed,
    this.color,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ios = _ios(context);
    return IconButton(
      onPressed: onPressed,
      color: color,
      tooltip: ios ? null : label,
      icon: Icon(
        ios ? CupertinoIcons.xmark : Icons.close,
        semanticLabel: ios ? label : null,
      ),
    );
  }
}

/// Save: on iOS the ✓ symbol in the prominent style, on Android the word
/// (D96). Dimmed, not hidden, while [onPressed] is null.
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
              disabledBackgroundColor: scheme.primary,
              disabledForegroundColor: scheme.onPrimary,
            ),
            icon: Icon(CupertinoIcons.checkmark, semanticLabel: label),
          )
        : TextButton(onPressed: onPressed, child: Text(label));
    return Opacity(opacity: onPressed == null ? dimmedAlpha : 1, child: button);
  }
}
