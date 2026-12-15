import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/domain/models/circle.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Birthday, Anniversary, In memory or Other.
class KindField extends StatelessWidget {
  const KindField({required this.kind, required this.onChanged, super.key});

  final OccasionKind kind;
  final ValueChanged<OccasionKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return DropdownButtonFormField<OccasionKind>(
      initialValue: kind,
      isExpanded: true,
      decoration: InputDecoration(labelText: strings.occasionField),
      items: [
        for (final kind in OccasionKind.values)
          DropdownMenuItem(
            value: kind,
            child: Text(switch (kind) {
              OccasionKind.birthday => strings.kindBirthday,
              OccasionKind.anniversary => strings.kindAnniversary,
              OccasionKind.memorial => strings.kindMemorial,
              OccasionKind.other => strings.kindOther,
            }),
          ),
      ],
      onChanged: (kind) => onChanged(kind!),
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
            decoration: InputDecoration(
              labelText: strings.secondPerson,
              hintText: strings.secondPersonHint,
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
        Text(strings.colorField, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.s),
        Wrap(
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
      ],
    );
  }
}

/// A new card's circle, from the circles there are (spec 010 makes them).
class CircleField extends StatelessWidget {
  const CircleField({
    required this.circles,
    required this.circleId,
    required this.onChanged,
    super.key,
  });

  final List<Circle> circles;
  final String? circleId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return DropdownButtonFormField<String?>(
      initialValue: circleId,
      isExpanded: true,
      decoration: InputDecoration(labelText: strings.circleField),
      items: [
        DropdownMenuItem(child: Text(strings.noCircle)),
        for (final circle in circles)
          DropdownMenuItem(value: circle.id, child: Text(circle.name)),
      ],
      onChanged: onChanged,
    );
  }
}
