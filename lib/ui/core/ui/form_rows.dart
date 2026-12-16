import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

bool _ios(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.iOS;

/// A row's leading icon, from each platform's own set (D95).
typedef RowIcon = ({IconData ios, IconData android});

Widget? _leading(BuildContext context, RowIcon? icon) => icon == null
    ? null
    : Icon(
        _ios(context) ? icon.ios : icon.android,
        size: AppSizes.rowIcon,
        color: FormColors.secondary(context),
      );

/// An iOS row's inset: the list row's own sides, with room above and below
/// for the least height iOS 26's rows have (D97).
EdgeInsetsGeometry formTilePadding({bool centred = false}) {
  const vertical = (AppSizes.rowMinHeight - AppSizes.iosRowLeading) / 2;
  return EdgeInsetsDirectional.fromSTEB(
    AppSpacing.m + AppSpacing.xs,
    vertical,
    centred ? AppSpacing.m + AppSpacing.xs : AppSpacing.m,
    vertical,
  );
}

/// The start and end inset of a row's own content, as the platform's
/// list rows have.
EdgeInsetsGeometry formRowPadding(BuildContext context) => EdgeInsets.symmetric(
  horizontal: _ios(context) ? AppSpacing.m + AppSpacing.xs : AppSpacing.m,
);

/// A form's surfaces and text levels (D92): Apple's grouped colours on iOS,
/// resolved for the context's brightness, contrast and elevation; Material's
/// nearest neutral tones on Android.
abstract final class FormColors {
  static bool _dark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color sheet(BuildContext context) => _ios(context)
      ? CupertinoColors.systemGroupedBackground.resolveFrom(context)
      : _dark(context)
      ? AppColors.formSheetDark
      : AppColors.formSheetLight;

  static Color group(BuildContext context) => _ios(context)
      ? CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context)
      : _dark(context)
      ? AppColors.formGroupDark
      : AppColors.formGroupLight;

  /// A label above a value, a row's value, a section header or footer.
  static Color secondary(BuildContext context) => _ios(context)
      ? CupertinoColors.secondaryLabel.resolveFrom(context)
      : Theme.of(context).colorScheme.onSurfaceVariant;

  /// A hint, only inside a field.
  static Color placeholder(BuildContext context) => _ios(context)
      ? CupertinoColors.placeholderText.resolveFrom(context)
      : Theme.of(context).colorScheme.onSurfaceVariant
            .withValues(alpha: AppColors.hintAlpha);

  static Color divider(BuildContext context) => _ios(context)
      ? CupertinoColors.separator.resolveFrom(context)
      : Theme.of(context).colorScheme.outlineVariant;
}

/// A row's value, trailing its title at the second text level.
TextStyle formValueStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodyLarge!
        .copyWith(color: FormColors.secondary(context));

/// A text field inside a group: no stroke, its label at the second text
/// level and its hint at the placeholder level (D92). On iOS the label is
/// the placeholder, as Reminders' fields; Android keeps the floating label
/// (D95).
InputDecoration formDecoration(
  BuildContext context, {
  required String label,
  String? hint,
  RowIcon? icon,
}) {
  final secondary = TextStyle(color: FormColors.secondary(context));
  final ios = _ios(context);
  final leading = _leading(context, icon);
  return InputDecoration(
    // As wide as a list row's leading slot, so the field lines up with the
    // rows around it (D97).
    icon: leading == null
        ? null
        : SizedBox(
            width: ios ? AppSizes.iosRowLeading : AppSizes.minTarget / 2,
            child: Center(child: leading),
          ),
    contentPadding: ios
        ? const EdgeInsets.symmetric(vertical: AppSpacing.m)
        : null,
    labelText: ios ? null : label,
    hintText: ios ? label : hint,
    labelStyle: secondary,
    floatingLabelStyle: secondary,
    hintStyle: TextStyle(color: FormColors.placeholder(context)),
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
  );
}

/// One choice from a short list (D89): a row whose value opens the system
/// menu with a checkmark on the current value; a pop-up button on iOS, a
/// Material menu on Android.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.icon,
    super.key,
  });

  final String label;
  final T value;
  final RowIcon? icon;

  /// Each value with its label, in menu order.
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  String get _current =>
      options.firstWhere((o) => o.$1 == value, orElse: () => options.first).$2;

  @override
  Widget build(BuildContext context) {
    if (_ios(context)) {
      return _CupertinoChoice(
        label: label,
        current: _current,
        icon: icon,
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
      );
    }
    return _MaterialChoice(
      label: label,
      icon: icon,
      current: _current,
      menuChildren: [
        for (final (option, text) in options)
          MenuItemButton(
            leadingIcon: option == value ? const Icon(Icons.check) : null,
            onPressed: () => onChanged(option),
            child: Text(text),
          ),
      ],
    );
  }
}

/// A row whose menu ticks several values, staying open as each is toggled;
/// the row shows [summary], such as "Family, Work" (D111).
class MultiChoiceField<T> extends StatelessWidget {
  const MultiChoiceField({
    required this.label,
    required this.values,
    required this.options,
    required this.summary,
    required this.onToggled,
    this.icon,
    super.key,
  });

  final String label;
  final Set<T> values;
  final RowIcon? icon;

  /// Each value with its label, in menu order.
  final List<(T, String)> options;
  final String summary;
  final ValueChanged<T> onToggled;

  @override
  Widget build(BuildContext context) {
    if (_ios(context)) {
      return _CupertinoChoice(
        label: label,
        current: summary,
        icon: icon,
        menuChildren: [
          for (final (option, text) in options)
            CupertinoMenuItem(
              requestCloseOnActivate: false,
              leading: values.contains(option)
                  ? const Icon(CupertinoIcons.checkmark)
                  : null,
              onPressed: () => onToggled(option),
              child: Text(text),
            ),
        ],
      );
    }
    return _MaterialChoice(
      label: label,
      icon: icon,
      current: summary,
      menuChildren: [
        for (final (option, text) in options)
          MenuItemButton(
            closeOnActivate: false,
            leadingIcon: values.contains(option)
                ? const Icon(Icons.check)
                : null,
            onPressed: () => onToggled(option),
            child: Text(text),
          ),
      ],
    );
  }
}

/// The whole row opens the menu, which hangs from the ⌃⌄ at the row's
/// trailing edge, as a pop-up button's menu (D89, D97).
class _CupertinoChoice extends StatefulWidget {
  const _CupertinoChoice({
    required this.label,
    required this.current,
    required this.menuChildren,
    this.icon,
  });

  final String label;
  final String current;
  final List<Widget> menuChildren;
  final RowIcon? icon;

  @override
  State<_CupertinoChoice> createState() => _CupertinoChoiceState();
}

class _CupertinoChoiceState extends State<_CupertinoChoice> {
  final _menu = MenuController();

  void _toggle() => _menu.isOpen ? _menu.close() : _menu.open();

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    value: widget.current,
    excludeSemantics: true,
    onTap: _menu.open,
    child: CupertinoListTile(
      padding: formTilePadding(),
      leading: _leading(context, widget.icon),
      title: Text(widget.label),
      additionalInfo: Text(widget.current),
      trailing: CupertinoMenuAnchor(
        controller: _menu,
        menuChildren: widget.menuChildren,
        child: Icon(
          CupertinoIcons.chevron_up_chevron_down,
          size: AppSizes.rowAccessory,
          color: FormColors.secondary(context),
        ),
      ),
      onTap: _toggle,
    ),
  );
}

/// The whole row opens the menu, which hangs from the value as on iOS.
class _MaterialChoice extends StatefulWidget {
  const _MaterialChoice({
    required this.label,
    required this.current,
    required this.menuChildren,
    this.icon,
  });

  final String label;
  final RowIcon? icon;
  final String current;
  final List<Widget> menuChildren;

  @override
  State<_MaterialChoice> createState() => _MaterialChoiceState();
}

class _MaterialChoiceState extends State<_MaterialChoice> {
  final _menu = MenuController();

  void _toggle() => _menu.isOpen ? _menu.close() : _menu.open();

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    value: widget.current,
    excludeSemantics: true,
    onTap: _menu.open,
    child: ValueRow(
      leading: widget.icon,
      title: widget.label,
      value: widget.current,
      icon: Icons.arrow_drop_down,
      wrapValue: (value) => MenuAnchor(
        controller: _menu,
        menuChildren: widget.menuChildren,
        child: value,
      ),
      onTap: _toggle,
    ),
  );
}

/// A Material row with its title and its value side by side; both wrap
/// rather than overflow at large text sizes.
class ValueRow extends StatelessWidget {
  const ValueRow({
    required this.title,
    required this.onTap,
    this.leading,
    this.value,
    this.icon,
    this.wrapValue,
    super.key,
  });

  final RowIcon? leading;
  final String title;
  final String? value;
  final IconData? icon;

  /// Wraps the value and its icon, such as in the menu that hangs from it.
  final Widget Function(Widget value)? wrapValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final trailing = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null)
          Flexible(
            child: Text(
              value!,
              textAlign: TextAlign.end,
              style: formValueStyle(context),
            ),
          ),
        if (icon != null) Icon(icon),
      ],
    );
    return ListTile(
      leading: _leading(context, leading),
      title: Row(
        spacing: AppSpacing.s,
        children: [
          Expanded(child: Text(title)),
          if (value != null || icon != null)
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: wrapValue?.call(trailing) ?? trailing,
              ),
            ),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Fields that belong together, so each row stands apart from the page
/// (D89, D92): an inset grouped list on iOS, the same rows in a rounded
/// Material container on Android.
class FieldGroup extends StatelessWidget {
  const FieldGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (_ios(context)) {
      return CupertinoListSection.insetGrouped(
        margin: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        children: children,
      );
    }
    return Material(
      color: FormColors.group(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(AppRadii.tile),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              Divider(
                height: AppSizes.hairline,
                thickness: AppSizes.hairline,
                indent: AppSpacing.m,
                color: FormColors.divider(context),
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// An on/off row in a group: iOS's switch row, or Material's switch tile.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final RowIcon? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (_ios(context)) {
      return MergeSemantics(
        child: CupertinoListTile(
          padding: formTilePadding(),
          leading: _leading(context, icon),
          title: _Wrapping(Text(title)),
          subtitle: subtitle == null ? null : _Wrapping(Text(subtitle!)),
          trailing: CupertinoSwitch(value: value, onChanged: onChanged),
        ),
      );
    }
    // iOS's switch clicks by itself; Material's doesn't (D29, D99).
    final changed = onChanged;
    return SwitchListTile(
      secondary: _leading(context, icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      value: value,
      onChanged: changed == null
          ? null
          : (on) {
              unawaited(AppHaptics.selection());
              changed(on);
            },
    );
  }
}

/// A destructive action at the end of a form: a centred red row with no
/// icon in its own group, as Calendar's Delete Event (D95).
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
    final title = Center(
      child: Text(label, style: TextStyle(color: red)),
    );
    return Semantics(
      button: true,
      child: _ios(context)
          ? CupertinoListTile(
              padding: formTilePadding(centred: true),
              title: title,
              onTap: onPressed,
            )
          : ListTile(
              contentPadding: formRowPadding(context),
              title: title,
              onTap: onPressed,
            ),
    );
  }
}

/// A title with its leading icon above content of its own, such as the
/// colour swatches.
class LabelRow extends StatelessWidget {
  const LabelRow({required this.icon, required this.title, super.key});

  final RowIcon icon;
  final Widget title;

  @override
  Widget build(BuildContext context) => _ios(context)
      ? CupertinoListTile(
          padding: formTilePadding(),
          leading: _leading(context, icon),
          title: title,
        )
      : ListTile(leading: _leading(context, icon), title: title);
}

/// A row with its value trailing, such as a time or a version, that opens
/// something when [onTap] is given; with [chevron], iOS's disclosure arrow.
/// A null [onTap] with [chevron] is an action whose screen comes later,
/// drawn disabled.
class NavRow extends StatelessWidget {
  const NavRow({
    required this.title,
    this.icon,
    this.value,
    this.onTap,
    this.chevron = false,
    super.key,
  });

  final RowIcon? icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final disabled = chevron && onTap == null;
    final ios = _ios(context);
    final valueText = value == null
        ? null
        : Text(
            value!,
            textAlign: TextAlign.end,
            style: formValueStyle(context),
          );
    // The value shares the title's room, so both wrap rather than overflow.
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: AppSpacing.s,
      children: [
        Flexible(child: Text(title)),
        if (valueText != null) Flexible(child: valueText),
      ],
    );
    final Widget tile;
    if (ios) {
      tile = CupertinoListTile(
        padding: formTilePadding(),
        leading: _leading(context, icon),
        title: _Wrapping(
          disabled
              ? DefaultTextStyle.merge(
                  style: TextStyle(
                    color: CupertinoColors.tertiaryLabel.resolveFrom(context),
                  ),
                  child: row,
                )
              : row,
        ),
        trailing: chevron ? const CupertinoListTileChevron() : null,
        onTap: onTap,
      );
    } else {
      tile = ListTile(
        enabled: !disabled,
        leading: _leading(context, icon),
        title: row,
        onTap: onTap,
      );
    }
    return Semantics(
      button: chevron,
      enabled: chevron ? !disabled : null,
      child: tile,
    );
  }
}

/// A row that does one thing, its title in the tint colour, as the
/// Settings app's action rows. In a group with icons, its title lines up
/// with theirs.
class ActionRow extends StatelessWidget {
  const ActionRow({
    required this.label,
    required this.onPressed,
    this.underIcons = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool underIcons;

  @override
  Widget build(BuildContext context) {
    final ios = _ios(context);
    final tint = ios
        ? CupertinoTheme.of(context).primaryColor
        : Theme.of(context).colorScheme.primary;
    final title = Text(label, style: TextStyle(color: tint));
    const space = SizedBox.square(dimension: AppSizes.rowIcon);
    return Semantics(
      button: true,
      child: ios
          ? CupertinoListTile(
              padding: formTilePadding(),
              leading: underIcons ? space : null,
              title: _Wrapping(title),
              onTap: onPressed,
            )
          : ListTile(
              leading: underIcons ? space : null,
              title: title,
              onTap: onPressed,
            ),
    );
  }
}

/// A title and a line of its own, with no control, such as a state.
class InfoRow extends StatelessWidget {
  const InfoRow({
    required this.title,
    required this.line,
    this.icon,
    super.key,
  });

  final RowIcon? icon;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: _ios(context)
        ? CupertinoListTile(
            padding: formTilePadding(),
            leading: _leading(context, icon),
            title: _Wrapping(Text(title)),
            subtitle: _Wrapping(Text(line)),
          )
        : ListTile(
            leading: _leading(context, icon),
            title: Text(title),
            subtitle: Text(line),
          ),
  );
}

/// One or two lines under a group, at the second text level, as a grouped
/// list's footer.
class GroupFooter extends StatelessWidget {
  const GroupFooter(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      _ios(context) ? AppSpacing.m + AppSpacing.xs : AppSpacing.m,
      AppSpacing.s,
      AppSpacing.m,
      0,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall!
          .copyWith(color: FormColors.secondary(context)),
    ),
  );
}

/// A group's title above it, at the second text level, as a grouped
/// list's header.
class GroupHeader extends StatelessWidget {
  const GroupHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: _ios(context) ? AppSpacing.m + AppSpacing.xs : AppSpacing.m,
      end: AppSpacing.m,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall!
            .copyWith(color: FormColors.secondary(context)),
      ),
    ),
  );
}

/// Lets text inside a `CupertinoListTile`, which allows one line, wrap at
/// large text sizes.
class _Wrapping extends StatelessWidget {
  const _Wrapping(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      DefaultTextStyle(style: DefaultTextStyle.of(context).style, child: child);
}

/// A field's `onTapOutside`: a tap anywhere else closes the keyboard, as
/// forms do on both platforms (D99).
void dismissKeyboard(PointerDownEvent event) =>
    FocusManager.instance.primaryFocus?.unfocus();
