import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/card_editor/widgets/editor_fields.dart'
    show ColorSwatches;
import 'package:datebook/ui/circles/view_models/circle_sheet_view_model.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/circle_card.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// New circle, or a circle's edit form: a name with suggested names, and
/// everyone to tick (stories 1.2, 1.3 and 3.1, D50, D51). Pops with the
/// circle's id when saved; [onNewCard] leaves for the editor instead.
class CircleSheet extends ConsumerStatefulWidget {
  const CircleSheet({required this.target, this.onNewCard, super.key});

  final CircleSheetTarget target;

  /// Shown in the edit form only (D51).
  final VoidCallback? onNewCard;

  @override
  ConsumerState<CircleSheet> createState() => _CircleSheetState();
}

class _CircleSheetState extends ConsumerState<CircleSheet> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  CircleSheetViewModel get _viewModel =>
      ref.read(circleSheetViewModelProvider(widget.target).notifier);

  void _suggest(String name) {
    _name.text = name;
    _viewModel.name(name);
  }

  Future<void> _save() async {
    final saved = await _viewModel.save();
    if (!mounted) return;
    switch (saved) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err():
        Note.of(context)
            .show(AppLocalizations.of(context).saveFailed, failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final provider = circleSheetViewModelProvider(widget.target);
    ref.listen(provider, (before, next) {
      if (before?.value == null && next.value != null) {
        _name.text = next.value!.name;
      }
    });
    final state = ref.watch(provider).value;
    final isNew = widget.target.circleId == null;
    final suggestions = [
      strings.circleSuggestFamily,
      strings.circleSuggestSchool,
      strings.circleSuggestUniversity,
      strings.circleSuggestWork,
    ];

    return CupertinoUserInterfaceLevel(
      data: CupertinoUserInterfaceLevelData.elevated,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: FormColors.sheet(context),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  title: isNew ? strings.newCircle : strings.editCircle,
                  saveLabel: isNew ? strings.createButton : strings.doneButton,
                  onClose: () => unawaited(Navigator.of(context).maybePop()),
                  onSave: state != null && state.canSave
                      ? () => unawaited(_save())
                      : null,
                ),
                if (state != null)
                  Expanded(
                    child: CustomScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.l,
                            AppSpacing.s,
                            AppSpacing.l,
                            0,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                FieldGroup(
                                  children: [
                                    Padding(
                                      padding: formRowPadding(context),
                                      child: TextField(
                                        controller: _name,
                                        autofocus: isNew,
                                        onTapOutside: dismissKeyboard,
                                        decoration: formDecoration(
                                          context,
                                          label: strings.nameField,
                                          icon: circleIcon,
                                        ),
                                        textCapitalization:
                                            TextCapitalization.words,
                                        textInputAction: TextInputAction.done,
                                        onChanged: _viewModel.name,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.s),
                                _Suggestions(
                                  names: suggestions,
                                  onPick: _suggest,
                                ),
                                const SizedBox(height: AppSpacing.l),
                                FieldGroup(
                                  children: [
                                    ColorSwatches(
                                      color: state.color,
                                      onChanged: _viewModel.color,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.l),
                                GroupHeader(strings.circlePeople),
                                const SizedBox(height: AppSpacing.s),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.l,
                            0,
                            AppSpacing.l,
                            AppSpacing.l,
                          ),
                          sliver: SliverGrid.list(
                            gridDelegate:
                                SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: AppSizes.pickerTile,
                                  mainAxisSpacing: AppSpacing.m,
                                  crossAxisSpacing: AppSpacing.s,
                                  mainAxisExtent: _tileHeight(context),
                                ),
                            children: [
                              if (!isNew && widget.onNewCard != null)
                                _NewCardTile(onPressed: widget.onNewCard!),
                              for (final person in state.people)
                                _PersonTile(
                                  name: person.name,
                                  initials: CardWords.initials([person.name]),
                                  colors: CardPalette.of(person.color)
                                      .sphere(Theme.of(context).brightness),
                                  ticked: state.ticked.contains(person.id),
                                  onToggle: () => _viewModel.toggle(person.id),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The sphere, a gap and two lines of name at the current text size.
double _tileHeight(BuildContext context) {
  final painter = TextPainter(
    text: TextSpan(
      text: List.filled(AppSizes.nameLines, 'Ag').join('\n'),
      style: Theme.of(context).textTheme.bodySmall,
    ),
    textScaler: MediaQuery.textScalerOf(context),
    textDirection: Directionality.of(context),
  )..layout();
  final lines = painter.height;
  painter.dispose();
  return AppSizes.pickerSphere + AppSpacing.xs + lines.ceilToDouble();
}

/// Close, the title and Create or Done, as the editor's bar (D96, D97).
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.saveLabel,
    required this.onClose,
    required this.onSave,
  });

  final String title;
  final String saveLabel;
  final VoidCallback onClose;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal:
            AppSpacing.m - (AppSizes.minTarget - AppSizes.barButton) / 2,
      ),
      child: Row(
        spacing: AppSpacing.s,
        children: [
          BarCloseButton(label: strings.closeButton, onPressed: onClose),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.of(context).sheetTitle,
              ),
            ),
          ),
          BarSaveButton(
            label: saveLabel,
            onPressed: onSave,
            dimmedAlpha: AppColors.dimmedAlpha,
          ),
        ],
      ),
    );
  }
}

/// One-tap names: iOS's tinted capsules, Material's suggestion chips (D50).
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.names, required this.onPick});

  final List<String> names;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final name in names)
          ios
              ? CupertinoButton.tinted(
                  sizeStyle: CupertinoButtonSize.medium,
                  minimumSize: const Size.square(AppSizes.barButton),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppSizes.barButton / 2),
                  ),
                  onPressed: () => onPick(name),
                  child: Text(name),
                )
              : ActionChip(label: Text(name), onPressed: () => onPick(name)),
      ],
    );
  }
}

/// A person to tick: their sphere with a tick when chosen, and their name.
class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.name,
    required this.initials,
    required this.colors,
    required this.ticked,
    required this.onToggle,
  });

  final String name;
  final String initials;
  final List<Color> colors;
  final bool ticked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ios = theme.platform == TargetPlatform.iOS;
    final tint = ios
        ? CupertinoTheme.of(context).primaryColor
        : theme.colorScheme.primary;
    return Semantics(
      button: true,
      checked: ticked,
      label: name,
      excludeSemantics: true,
      onTap: onToggle,
      child: InkWell(
        onTap: onToggle,
        borderRadius: const BorderRadius.all(AppRadii.tile),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                FaceSphere(
                  initials: initials,
                  colors: colors,
                  size: AppSizes.pickerSphere,
                ),
                if (ticked)
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: FormColors.sheet(context),
                      ),
                      child: Icon(
                        ios
                            ? CupertinoIcons.checkmark_circle_fill
                            : Icons.check_circle,
                        color: tint,
                        size: AppSizes.pickerTick,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: AppSizes.nameLines,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// New card, first in the edit form's grid (story 4.1, D51).
class _NewCardTile extends StatelessWidget {
  const _NewCardTile({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ios = theme.platform == TargetPlatform.iOS;
    final tint = ios
        ? CupertinoTheme.of(context).primaryColor
        : theme.colorScheme.primary;
    return Semantics(
      button: true,
      label: strings.newCardTitle,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        borderRadius: const BorderRadius.all(AppRadii.tile),
        child: Column(
          children: [
            SizedBox.square(
              dimension: AppSizes.pickerSphere,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: FormColors.group(context),
                ),
                child: Icon(ios ? CupertinoIcons.add : Icons.add, color: tint),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              strings.newCardTitle,
              textAlign: TextAlign.center,
              maxLines: AppSizes.nameLines,
              style: theme.textTheme.bodySmall?.copyWith(color: tint),
            ),
          ],
        ),
      ),
    );
  }
}
