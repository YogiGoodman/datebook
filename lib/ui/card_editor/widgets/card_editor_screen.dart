import 'dart:async';
import 'dart:math';

import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/domain/dates/date_validation.dart';
import 'package:datebook/domain/dates/upcoming.dart';
import 'package:datebook/domain/models/card_draft.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/domain/models/occasion_card.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/card_editor/view_models/card_editor_view_model.dart';
import 'package:datebook/ui/card_editor/widgets/date_field.dart';
import 'package:datebook/ui/card_editor/widgets/editor_fields.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/localization/formatting.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/confirm.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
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

  void _say(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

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
    return CardView.from(
      entry,
      const {},
      photosDirectory: state.photosDirectory,
    );
  }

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
      child: Scaffold(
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
                onSave: draft.isComplete ? () => unawaited(_save(draft)) : null,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.l,
                    AppSpacing.s,
                    AppSpacing.l,
                    AppSpacing.l + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Preview(
                        child: switch (_preview(state)) {
                          final card? => DateCard(card: card, sideBySide: true),
                          null => _BlankCard(
                            draft: draft,
                            photosDirectory: state.photosDirectory,
                          ),
                        },
                      ),
                      if (draft.people.length == 1)
                        Center(
                          child: TextButton.icon(
                            onPressed: () => unawaited(_choosePhoto()),
                            icon: const Icon(Icons.photo_outlined),
                            label: Text(
                              draft.people.first.photoPath == null
                                  ? strings.choosePhoto
                                  : strings.changePhoto,
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.m),
                      TextField(
                        controller: _name,
                        decoration: InputDecoration(
                          labelText: strings.nameField,
                        ),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onChanged: _viewModel.name,
                      ),
                      const SizedBox(height: AppSpacing.m),
                      KindField(
                        kind: draft.kind,
                        onChanged: _viewModel.chooseKind,
                      ),
                      if (draft.kind == OccasionKind.anniversary) ...[
                        const SizedBox(height: AppSpacing.m),
                        SecondPersonField(
                          name: draft.people[1].name,
                          suggest: state.partnersFor,
                          onTyped: _viewModel.nameSecond,
                          onChosen: _viewModel.chooseSecond,
                        ),
                      ],
                      if (draft.kind == OccasionKind.other) ...[
                        const SizedBox(height: AppSpacing.m),
                        TextField(
                          controller: _label,
                          decoration: InputDecoration(
                            labelText: strings.labelField,
                            hintText: strings.labelHint,
                          ),
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (label) => _viewModel.edit(
                            (draft) => draft.copyWith(label: label),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.m),
                      _DateButton(
                        draft: draft,
                        onPressed: () => unawaited(
                          _pickDate(state, withYear: draft.year != null),
                        ),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(strings.yearKnown),
                        value: draft.year != null,
                        onChanged: draft.month == null
                            ? null
                            : (on) => on
                                  ? unawaited(_pickDate(state, withYear: true))
                                  : _viewModel.edit(
                                      (draft) => draft.copyWith(year: null),
                                    ),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      ColorSwatches(
                        color: draft.color,
                        onChanged: (color) => _viewModel.edit(
                          (draft) => draft.copyWith(color: color),
                        ),
                      ),
                      if (state.isNew) ...[
                        const SizedBox(height: AppSpacing.m),
                        CircleField(
                          circles: state.circles,
                          circleId: draft.circleId,
                          onChanged: (id) => _viewModel.edit(
                            (draft) => draft.copyWith(circleId: id),
                          ),
                        ),
                      ],
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(strings.dayBeforeField),
                        value: draft.remindDayBefore,
                        onChanged: (on) => _viewModel.edit(
                          (draft) => draft.copyWith(remindDayBefore: on),
                        ),
                      ),
                      if (!state.isNew) ...[
                        const SizedBox(height: AppSpacing.l),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(context)
                                .colorScheme
                                .error,
                          ),
                          onPressed: () => unawaited(_delete(state)),
                          child: Text(strings.cardActionDelete),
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
    );
  }
}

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
    // The title sits under the buttons, so all three fit at 200% text.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: TextButton(
                  onPressed: onCancel,
                  child: Text(strings.cancelButton),
                ),
              ),
              Flexible(
                child: Opacity(
                  opacity: onSave == null ? AppColors.dimmedAlpha : 1,
                  child: TextButton(
                    onPressed: onSave,
                    child: Text(strings.saveButton),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
            child: Semantics(
              header: true,
              child: Text(title, style: AppTypography.cardName),
            ),
          ),
        ],
      ),
    );
  }
}

/// A miniature of the card, laid out at least as wide as a phone and
/// scaled down to fit; the fields below carry the text at the reader's size.
class _Preview extends StatelessWidget {
  const _Preview({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSizes.editorPreview,
    child: LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: max(constraints.maxWidth, AppSizes.editorPreviewWidth),
          height: AppSizes.editorPreview,
          child: MediaQuery.withNoTextScaling(
            child: ExcludeSemantics(child: child),
          ),
        ),
      ),
    ),
  );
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
    return Semantics(
      label: month == null ? null : strings.dateField,
      child: OutlinedButton(onPressed: onPressed, child: Text(text)),
    );
  }
}

/// The card before it has a date: its colour, initials and name.
class _BlankCard extends StatelessWidget {
  const _BlankCard({required this.draft, required this.photosDirectory});

  final CardDraft draft;
  final String photosDirectory;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final swatch = CardPalette.of(draft.color);
    final ink = swatch.ink(brightness);
    final names = [for (final person in draft.people) person.name.trim()]
      ..removeWhere((name) => name.isEmpty);
    return CardSurface(
      fill: swatch.fill(brightness),
      ink: ink,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Row(
          children: [
            FaceSphere(
              initials: CardWords.initials(names),
              photo: switch (draft.people) {
                [DraftPerson(:final photoPath?)] =>
                  '$photosDirectory/$photoPath',
                _ => null,
              },
              colors: swatch.sphere(brightness),
              size: AppSizes.sphereMin,
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Text(
                joinNames(AppLocalizations.of(context), names),
                style: AppTypography.cardName.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
