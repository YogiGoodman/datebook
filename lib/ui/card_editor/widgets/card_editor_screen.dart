import 'dart:async';
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/animal_face.dart';
import 'package:datebook/domain/models/card_draft.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/domain/models/person.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/card_editor/view_models/card_editor_view_model.dart';
import 'package:datebook/ui/card_editor/widgets/animal_sheet.dart';
import 'package:datebook/ui/card_editor/widgets/date_field.dart';
import 'package:datebook/ui/card_editor/widgets/editor_fields.dart';
import 'package:datebook/ui/card_editor/widgets/editor_header.dart';
import 'package:datebook/ui/card_editor/widgets/photo_actions.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/localization/formatting.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/confirm.dart';
import 'package:datebook/ui/core/ui/fitted_name.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/note_pill.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Adding or changing a card (spec 007). Pops with the saved card's id.
class CardEditorScreen extends ConsumerStatefulWidget {
  const CardEditorScreen({required this.target, super.key});

  final EditorTarget target;

  @override
  ConsumerState<CardEditorScreen> createState() => _CardEditorScreenState();
}

class _CardEditorScreenState extends ConsumerState<CardEditorScreen> {
  final _name = TextEditingController();
  final _label = TextEditingController();
  var _leaving = false;

  CardEditorViewModel get _viewModel =>
      ref.read(cardEditorViewModelProvider(widget.target).notifier);

  @override
  void dispose() {
    _name.dispose();
    _label.dispose();
    super.dispose();
  }

  void _leave([String? savedId]) {
    if (savedId == null) unawaited(_viewModel.discard());
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(savedId);
    });
  }

  Future<void> _save(CardDraft draft) async {
    final strings = AppLocalizations.of(context);
    final result = await _viewModel.save();
    if (!mounted) return;
    switch (result) {
      case Ok():
        unawaited(AppHaptics.saved());
        _leave(draft.occasionId);
      case Err(error: InvalidOccasion(:final reason)):
        _say(switch (reason) {
          InvalidDateReason.notALeapYear => strings.notALeapYear(draft.year!),
          InvalidDateReason.yearOutOfRange => strings.yearOutOfRange,
          InvalidDateReason.noSuchDay => strings.saveFailed,
        });
      case Err():
        _say(strings.saveFailed);
    }
  }

  void _say(String message) => Note.of(context).show(message, failed: true);

  Future<void> _pickDate(
    CardEditorState state, {
    required bool withYear,
  }) async {
    final draft = state.draft;
    final picked = await pickDate(
      context,
      today: state.today,
      withYear: withYear,
      month: draft.month,
      day: draft.day,
      year: draft.year,
    );
    if (picked == null) return;
    _viewModel.edit(
      (draft) => draft.copyWith(
        month: picked.month,
        day: picked.day,
        year: withYear ? picked.year : null,
      ),
    );
  }

  Future<void> _choosePhoto() async {
    final strings = AppLocalizations.of(context);
    if (!await _viewModel.choosePhoto() && mounted) _say(strings.photoFailed);
  }

  Future<void> _chooseAnimal(List<AnimalFace> faces) async {
    final strings = AppLocalizations.of(context);
    final face = await chooseAnimalFace(context, faces);
    if (face == null || !mounted) return;
    if (!await _viewModel.chooseAnimal(face) && mounted) {
      _say(strings.photoFailed);
    }
  }

  /// With a photo, or where animals are offered, the choices go in the
  /// platform's action sheet (D86, D132); otherwise the picker opens.
  Future<void> _photoTapped({
    required bool hasPhoto,
    required List<AnimalFace> faces,
  }) async {
    if (!hasPhoto && faces.isEmpty) return _choosePhoto();
    final action = await choosePhotoAction(
      context,
      hasPhoto: hasPhoto,
      animals: faces.isNotEmpty,
    );
    if (!mounted) return;
    switch (action) {
      case PhotoAction.photo:
        await _choosePhoto();
      case PhotoAction.animal:
        await _chooseAnimal(faces);
      case PhotoAction.remove:
        _viewModel.removePhoto();
      case null:
        break;
    }
  }

  Future<void> _delete(CardEditorState state) async {
    final card = _preview(state);
    if (card == null) return;
    await deleteAfterConfirming(context, card, () async {
      final deleted = await _viewModel.delete();
      if (deleted && mounted) _leave();
      return deleted;
    });
  }

  Future<bool> _confirmDiscard() {
    final strings = AppLocalizations.of(context);
    return confirm(
      context,
      title: strings.discardTitle,
      cancelLabel: strings.discardKeep,
      confirmLabel: strings.discardConfirm,
      destructive: true,
    );
  }

  /// The card as it will be saved, or null until it has a date.
  CardView? _preview(CardEditorState state) {
    final draft = state.draft;
    if (draft.month == null || draft.day == null) return null;
    final people = draft.toPeople(state.people, newColor: draft.color);
    final entry = upcoming([
      OccasionCard(occasion: draft.toOccasion(), people: people),
    ], state.today).single;
    return CardView.from(entry, state.draftCircles);
  }

  /// The card as it will be saved: its colour, photo, name, and what the
  /// date means once there is one.
  Widget _header(CardEditorState state) {
    final strings = AppLocalizations.of(context);
    final words = CardWords.of(context);
    final draft = state.draft;
    final names = [
      for (final person in draft.people)
        if (person.name.trim() case final name when name.isNotEmpty) name,
    ];
    final canPhoto =
        draft.kind == OccasionKind.anniversary || draft.people.length == 1;
    final photoPath = canPhoto ? draft.shownPhoto : null;
    final faces = AnimalFace.offeredFor(draft.kind);
    final (month, day) = (draft.month, draft.day);
    final List<String> lines;
    var countdown = '';
    if (month == null || day == null) {
      lines = [
        if (draft.kind == OccasionKind.other)
          draft.label?.trim() ?? ''
        else
          words.kindName(draft.kind),
      ];
    } else {
      final card = _preview(state)!;
      countdown = words.countdown(card.daysAway);
      lines = [
        words.meaning(card),
        strings.editorWhen(
          words.detail(card),
          words.editorDate(month, day, draft.year),
        ),
      ];
    }
    return EditorHeader(
      names: joinNames(strings, names),
      initials: CardWords.initials(names),
      color: draft.color,
      lines: lines,
      countdown: countdown,
      kind: draft.kind,
      circle: words.circlesLabel([
        for (final circle in state.cardCircles)
          CircleMark(id: circle.id, name: circle.name, color: circle.color),
      ]),
      circleColor: state.cardCircles.firstOrNull?.color,
      photo: photoPath == null ? null : '${state.photosDirectory}/$photoPath',
      onPhoto: canPhoto
          ? () => unawaited(
              _photoTapped(hasPhoto: photoPath != null, faces: faces),
            )
          : null,
      photoLabel: photoPath != null
          ? strings.changePhoto
          : faces.isEmpty
          ? strings.choosePhoto
          : strings.choosePicture,
    );
  }

  /// On iOS a field sits in its row's padding, lined up with the rows'
  /// titles, with no line of its own.
  /// A field inside a group, inset like the rows around it.
  Widget _row(Widget field) => Padding(
    padding: formRowPadding(context),
    child: SizedBox(width: double.infinity, child: field),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final provider = cardEditorViewModelProvider(widget.target);
    ref.listen(provider, (before, next) {
      if (before?.value == null && next.value != null) {
        _name.text = next.value!.draft.people.first.name;
        _label.text = next.value!.draft.label ?? '';
      }
      if (next.hasError) _leave();
    });
    final state = ref.watch(provider).value;
    if (state == null) return const Scaffold();
    final draft = state.draft;

    return PopScope(
      canPop: _leaving || !state.hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _confirmDiscard() && mounted) _leave();
      },
      // A sheet in front of the cards, at Apple's elevated level (D92).
      child: CupertinoUserInterfaceLevel(
        data: CupertinoUserInterfaceLevelData.elevated,
        child: Builder(
          builder: (context) => Scaffold(
            backgroundColor: FormColors.sheet(context),
            resizeToAvoidBottomInset: false,
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(
                    title: state.isNew
                        ? strings.newCardTitle
                        : strings.editCardTitle,
                    onCancel: () => unawaited(Navigator.of(context).maybePop()),
                    onSave: draft.isComplete
                        ? () => unawaited(_save(draft))
                        : null,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.l,
                        AppSpacing.s,
                        AppSpacing.l,
                        AppSpacing.l + MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(state),
                          const SizedBox(height: AppSpacing.l),
                          FieldGroup(
                            children: [
                              _row(
                                TextField(
                                  controller: _name,
                                  onTapOutside: dismissKeyboard,
                                  decoration: formDecoration(
                                    context,
                                    label: strings.nameField,
                                    icon: EditorIcons.name,
                                  ),
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.done,
                                  maxLength: Person.maxNameLength,
                                  buildCounter:
                                      (
                                        context, {
                                        required currentLength,
                                        required isFocused,
                                        required maxLength,
                                      }) =>
                                          maxLength! - currentLength >
                                              AppSizes.nameCounterWithin
                                          ? null
                                          : Text(
                                              strings.nameCounter(
                                                currentLength,
                                                maxLength,
                                              ),
                                            ),
                                  onChanged: _viewModel.name,
                                ),
                              ),
                              KindField(
                                kind: draft.kind,
                                onChanged: _viewModel.chooseKind,
                              ),
                              if (draft.kind == OccasionKind.anniversary)
                                _row(
                                  SecondPersonField(
                                    name: draft.people[1].name,
                                    onTyped: _viewModel.nameSecond,
                                  ),
                                ),
                              if (draft.kind == OccasionKind.other)
                                _row(
                                  TextField(
                                    controller: _label,
                                    onTapOutside: dismissKeyboard,
                                    decoration: formDecoration(
                                      context,
                                      label: strings.labelField,
                                      hint: strings.labelHint,
                                      icon: EditorIcons.label,
                                    ),
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    onChanged: (label) => _viewModel.edit(
                                      (draft) => draft.copyWith(label: label),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.l),
                          FieldGroup(
                            children: [
                              _DateButton(
                                draft: draft,
                                onPressed: () => unawaited(
                                  _pickDate(
                                    state,
                                    withYear: draft.year != null,
                                  ),
                                ),
                              ),
                              SwitchRow(
                                icon: EditorIcons.year,
                                title: strings.yearKnown,
                                value: draft.year != null,
                                onChanged: draft.month == null
                                    ? null
                                    : (on) => on
                                          ? unawaited(
                                              _pickDate(state, withYear: true),
                                            )
                                          : _viewModel.edit(
                                              (draft) =>
                                                  draft.copyWith(year: null),
                                            ),
                              ),
                              SwitchRow(
                                icon: EditorIcons.remind,
                                title: strings.dayBeforeField,
                                value: draft.remindDayBefore,
                                onChanged: (on) => _viewModel.edit(
                                  (draft) =>
                                      draft.copyWith(remindDayBefore: on),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.l),
                          FieldGroup(
                            children: [
                              ColorSwatches(
                                color: draft.color,
                                onChanged: (color) => _viewModel.edit(
                                  (draft) => draft.copyWith(color: color),
                                ),
                              ),
                              if (state.circles.isNotEmpty)
                                CirclesField(
                                  circles: state.circles,
                                  circleIds: draft.circleIds,
                                  onToggled: _viewModel.toggleCircle,
                                ),
                            ],
                          ),
                          if (!state.isNew) ...[
                            const SizedBox(height: AppSpacing.l),
                            FieldGroup(
                              children: [
                                DestructiveRow(
                                  label: strings.cardActionDelete,
                                  onPressed: () => unawaited(_delete(state)),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cancel, the title and Save in one bar (HIG Sheets, D96); the title drops
/// under the buttons only when the three can't share a line.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.onCancel,
    required this.onSave,
  });

  final String title;
  final VoidCallback onCancel;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final cancel = BarCloseButton(
      label: strings.cancelButton,
      onPressed: onCancel,
    );
    final save = BarSaveButton(
      label: strings.saveButton,
      onPressed: onSave,
      dimmedAlpha: AppColors.dimmedAlpha,
    );
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: AppText.of(context).sheetTitle,
      ),
    );
    // Inset like the system's bars (D97); the 48pt targets pad the circles.
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal:
            AppSpacing.m - (AppSizes.minTarget - AppSizes.barButton) / 2,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scaler = MediaQuery.textScalerOf(context);
          final direction = Directionality.of(context);
          final base = DefaultTextStyle.of(context).style;
          final button = base.merge(Theme.of(context).textTheme.labelLarge);
          // A filled word button is its label plus its padding on both sides.
          final side = ios
              ? AppSizes.minTarget
              : max(
                  AppSizes.minTarget,
                  lineWidth(strings.saveButton, button, scaler, direction) +
                      2 * AppSpacing.l,
                );
          final titleWidth = lineWidth(
            title,
            base.merge(AppText.of(context).sheetTitle),
            scaler,
            direction,
          );
          final inline =
              2 * side + titleWidth + 2 * AppSpacing.s <= constraints.maxWidth;
          if (inline) {
            return Row(
              children: [
                SizedBox(
                  width: side,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: cancel,
                  ),
                ),
                Expanded(child: heading),
                SizedBox(
                  width: side,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: save,
                  ),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: cancel),
                  Flexible(child: save),
                ],
              ),
              heading,
            ],
          );
        },
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.draft, required this.onPressed});

  final CardDraft draft;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final (month, day) = (draft.month, draft.day);
    final text = month == null || day == null
        ? strings.addDate
        : CardWords.of(context).editorDate(month, day, draft.year);
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return Semantics(
        button: true,
        label: strings.dateField,
        value: month == null ? null : text,
        excludeSemantics: month != null,
        onTap: onPressed,
        child: CupertinoListTile(
          padding: formTilePadding(),
          leading: Icon(
            EditorIcons.date.ios,
            size: AppSizes.rowIcon,
            color: FormColors.secondary(context),
          ),
          // The value shares the title's room so a long date ends in an
          // ellipsis rather than overflowing.
          title: month == null
              ? Text(text)
              : Row(
                  spacing: AppSpacing.s,
                  children: [
                    Text(strings.dateField),
                    Expanded(
                      child: Text(
                        text,
                        textAlign: TextAlign.end,
                        style: formValueStyle(context),
                      ),
                    ),
                  ],
                ),
          trailing: const CupertinoListTileChevron(),
          onTap: onPressed,
        ),
      );
    }
    return Semantics(
      button: true,
      label: strings.dateField,
      value: month == null ? null : text,
      excludeSemantics: month != null,
      onTap: onPressed,
      child: ValueRow(
        leading: EditorIcons.date,
        title: month == null ? text : strings.dateField,
        value: month == null ? null : text,
        onTap: onPressed,
      ),
    );
  }
}
