import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// One choice from a short list, with the platform's control (D89): on iOS
/// a row whose value is a pop-up button, opening the system menu with a
/// checkmark on the current value; on Android an exposed dropdown menu.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String label;
  final T value;

  /// Each value with its label, in menu order.
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  String get _current =>
      options.firstWhere((o) => o.$1 == value, orElse: () => options.first).$2;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoMenuAnchor(
        menuChildren: [
          for (final (option, text) in options)
            CupertinoMenuItem(
              leading: option == value
                  ? const Icon(CupertinoIcons.checkmark)
                  : null,
              onPressed: () => onChanged(option),
              child: Text(text),
            ),
        ],
        builder: (context, controller, _) => Semantics(
          button: true,
          label: label,
          value: _current,
          excludeSemantics: true,
          onTap: controller.open,
          child: CupertinoListTile(
            title: Text(label),
            additionalInfo: Text(_current),
            trailing: const Icon(CupertinoIcons.chevron_up_chevron_down),
            onTap: controller.isOpen ? controller.close : controller.open,
          ),
        ),
      );
    }
    return DropdownMenu<T>(
      label: Text(label),
      initialSelection: value,
      expandedInsets: EdgeInsets.zero,
      requestFocusOnTap: false,
      inputDecorationTheme: const InputDecorationTheme(filled: true),
      dropdownMenuEntries: [
        for (final (option, text) in options)
          DropdownMenuEntry(value: option, label: text),
      ],
      onSelected: (option) {
        if (option is T) onChanged(option);
      },
    );
  }
}

/// Fields that belong together: an inset grouped list on iOS, so each row
/// stands apart from the page (D89); spaced fields on Android.
class FieldGroup extends StatelessWidget {
  const FieldGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoListSection.insetGrouped(
        margin: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        children: children,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.m,
      children: children,
    );
  }
}

/// An on/off row: iOS's switch row inside a group, or Material's adaptive
/// switch tile.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return MergeSemantics(
        child: CupertinoListTile(
          title: Text(title),
          trailing: CupertinoSwitch(value: value, onChanged: onChanged),
        ),
      );
    }
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// A destructive action at the end of a form: a red row on iOS, as Contacts'
/// Delete Contact; a red text button on Android.
class DestructiveRow extends StatelessWidget {
  const DestructiveRow({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.error;
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return Semantics(
        button: true,
        child: CupertinoListTile(
          title: Text(label, style: TextStyle(color: red)),
          onTap: onPressed,
        ),
      );
    }
    return TextButton(
      style: TextButton.styleFrom(foregroundColor: red),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
