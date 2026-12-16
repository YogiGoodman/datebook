import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/circle_card.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:material_ui/material_ui.dart';

/// The editor rows' leading icons (D95). Apple's set has no palette, so
/// Colour has a paintbrush on iOS.
abstract final class EditorIcons {
  static const RowIcon name = (
    ios: CupertinoIcons.person,
    android: Icons.person_outline,
  );
  static const RowIcon secondPerson = (
    ios: CupertinoIcons.person_2,
    android: Icons.people_outline,
  );
  static const RowIcon label = (
    ios: CupertinoIcons.tag,
    android: Icons.label_outline,
  );
  static const RowIcon occasion = (
    ios: CupertinoIcons.gift,
    android: Icons.card_giftcard_outlined,
  );
  static const RowIcon date = (
    ios: CupertinoIcons.calendar,
    android: Icons.calendar_today_outlined,
  );
  static const RowIcon year = (ios: CupertinoIcons.number, android: Icons.tag);
  static const RowIcon remind = (
    ios: CupertinoIcons.bell,
    android: Icons.notifications_none_outlined,
  );
  static const RowIcon color = (
    ios: CupertinoIcons.paintbrush,
    android: Icons.palette_outlined,
  );
  static const RowIcon circle = circleIcon;
}

/// Birthday, Anniversary, In memory or Other.
class KindField extends StatelessWidget {
  const KindField({required this.kind, required this.onChanged, super.key});

  final OccasionKind kind;
  final ValueChanged<OccasionKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ChoiceField<OccasionKind>(
      icon: EditorIcons.occasion,
      label: strings.occasionField,
      value: kind,
      options: [
        for (final kind in OccasionKind.values)
          (
            kind,
            switch (kind) {
              OccasionKind.birthday => strings.kindBirthday,
              OccasionKind.anniversary => strings.kindAnniversary,
              OccasionKind.memorial => strings.kindMemorial,
              OccasionKind.other => strings.kindOther,
            },
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// An anniversary's second person: someone already in Datebook, or a new
/// name (story 2.1).
class SecondPersonField extends StatelessWidget {
  const SecondPersonField({
    required this.name,
    required this.suggest,
    required this.onTyped,
    required this.onChosen,
    super.key,
  });

  final String name;
  final List<Person> Function(String query) suggest;
  final ValueChanged<String> onTyped;
  final ValueChanged<Person> onChosen;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Autocomplete<Person>(
      initialValue: TextEditingValue(text: name),
      displayStringForOption: (person) => person.name,
      optionsBuilder: (value) => suggest(value.text),
      onSelected: onChosen,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
          TextField(
            controller: controller,
            focusNode: focusNode,
            onTapOutside: dismissKeyboard,
            decoration: formDecoration(
              context,
              label: strings.secondPerson,
              hint: strings.secondPersonHint,
              icon: EditorIcons.secondPerson,
            ),
            textCapitalization: TextCapitalization.words,
            onChanged: onTyped,
            onSubmitted: (_) => onSubmitted(),
          ),
    );
  }
}

/// The seven card colours; the card above changes as one is tapped
/// (story 5.3).
class ColorSwatches extends StatelessWidget {
  const ColorSwatches({
    required this.color,
    required this.onChanged,
    super.key,
  });

  final CardColor color;
  final ValueChanged<CardColor> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final outline = Theme.of(context).colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelRow(
          icon: EditorIcons.color,
          title: Text(strings.colorField, style: formValueStyle(context)),
        ),
        Padding(
          padding: formRowPadding(context)
              .add(const EdgeInsets.only(bottom: AppSpacing.s)),
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final option in CardColor.values)
                Semantics(
                  label: strings.colorName(option.name),
                  button: true,
                  selected: option == color,
                  excludeSemantics: true,
                  onTap: () => onChanged(option),
                  child: InkResponse(
                    onTap: () => onChanged(option),
                    child: SizedBox.square(
                      dimension: AppSizes.minTarget,
                      child: Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: CardPalette.of(option).fill(brightness),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: option == color
                                  ? outline
                                  : outline.withValues(
                                      alpha: AppColors.segmentTrackAlpha,
                                    ),
                              width: option == color
                                  ? AppSizes.focusRing
                                  : AppSizes.hairline,
                            ),
                          ),
                          child: const SizedBox.square(
                            dimension: AppSizes.swatch,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The card's circles, ticked in a menu that stays open (D111).
class CirclesField extends StatelessWidget {
  const CirclesField({
    required this.circles,
    required this.circleIds,
    required this.onToggled,
    super.key,
  });

  final List<Circle> circles;
  final Set<String> circleIds;
  final ValueChanged<String> onToggled;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ticked = [
      for (final circle in circles)
        if (circleIds.contains(circle.id)) circle.name,
    ];
    return MultiChoiceField<String>(
      icon: EditorIcons.circle,
      label: strings.circlesField,
      values: circleIds,
      options: [for (final circle in circles) (circle.id, circle.name)],
      summary: ticked.isEmpty
          ? strings.noCircle
          : ticked.join(strings.listSeparator),
      onToggled: onToggled,
    );
  }
}
