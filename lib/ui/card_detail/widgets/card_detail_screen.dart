import 'dart:async';

import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/card_detail/view_models/card_detail_view_model.dart';
import 'package:datebook/ui/card_detail/widgets/detail_dismiss.dart';
import 'package:datebook/ui/circles/widgets/add_to_circle.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_hero.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/date_tile.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/fitted_name.dart';
import 'package:datebook/ui/export/widgets/share_card_action.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A card opened into everything about it (spec 006).
class CardDetailScreen extends ConsumerWidget {
  const CardDetailScreen({required this.occasionId, super.key});

  final String occasionId;

  /// Back to the stack; from a cold deep link there is nothing to pop to.
  void _close(BuildContext context, {bool gone = false}) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(gone ? Routes.comingUp : Routes.comingUpAt(occasionId));
    }
  }

  void _onAction(BuildContext context, WidgetRef ref, CardAction action) {
    final state = ref.read(cardDetailViewModelProvider(occasionId)).value;
    if (state == null) return;
    if (action == CardAction.edit) {
      unawaited(context.push(Routes.editCard(occasionId)));
      return;
    }
    if (action == CardAction.addToCircle) {
      unawaited(addToCircle(context, ref, occasionId));
      return;
    }
    if (action == CardAction.share) {
      unawaited(shareCardFrom(context, ref, state.card));
      return;
    }
    if (action != CardAction.delete) return;
    final viewModel = ref.read(
      cardDetailViewModelProvider(occasionId).notifier,
    );
    unawaited(deleteAfterConfirming(context, state.card, viewModel.delete));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = cardDetailViewModelProvider(occasionId);
    ref.listen(provider, (_, next) {
      if (next case AsyncData(value: null)) _close(context, gone: true);
    });
    final state = ref.watch(provider).value;
    if (state == null) return const SizedBox.shrink();

    final brightness = Theme.of(context).brightness;
    final swatch = CardPalette.of(state.card.color);
    final fill = swatch.fill(brightness);
    final ink = swatch.ink(brightness);
    final secondary = MediaQuery.highContrastOf(context)
        ? ink
        : ink.withValues(alpha: AppColors.secondaryInkAlpha);
    final palette = (fill: fill, ink: ink, secondary: secondary);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DetailDismiss(
        onDismiss: () => _close(context),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CardHero(
              occasionId: occasionId,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: const BorderRadius.all(AppRadii.card),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _UnderBar(
                      fill: fill,
                      bar: _TopBar(
                        ink: ink,
                        onClose: () => _close(context),
                        onEdit: () => _onAction(context, ref, CardAction.edit),
                      ),
                      body: (top) =>
                          _Body(state: state, palette: palette, top: top),
                    ),
                  ),
                  CardActionsRow(
                    ink: ink,
                    actions: const [
                      CardAction.addToCircle,
                      CardAction.share,
                      CardAction.delete,
                    ],
                    onSelected: (action) => _onAction(context, ref, action),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _Palette = ({Color fill, Color ink, Color secondary});

/// The content scrolls under the status bar and Close and Edit, as Wallet's
/// passes, fading out at the top edge rather than being cut (D99).
class _UnderBar extends StatefulWidget {
  const _UnderBar({required this.fill, required this.bar, required this.body});

  final Color fill;
  final Widget bar;
  final Widget Function(double top) body;

  @override
  State<_UnderBar> createState() => _UnderBarState();
}

class _UnderBarState extends State<_UnderBar> {
  // The bar's usual height, until it has been measured.
  double _barHeight = AppSizes.minTarget + AppSpacing.m;

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.paddingOf(context).top;
    final fadeEnd = safeTop + AppSpacing.l;
    return Stack(
      children: [
        Positioned.fill(child: widget.body(safeTop + _barHeight)),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: fadeEnd,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: AppRadii.card),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [widget.fill, widget.fill, widget.fill.withAlpha(0)],
                  stops: [0, safeTop / fadeEnd, 1],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: safeTop,
          left: 0,
          right: 0,
          child: _HeightReporter(
            onHeight: (height) {
              if (mounted && height != _barHeight) {
                setState(() => _barHeight = height);
              }
            },
            child: widget.bar,
          ),
        ),
      ],
    );
  }
}

/// Tells [onHeight] its child's height after layout, such as a bar that
/// grows with the text size.
class _HeightReporter extends SingleChildRenderObjectWidget {
  const _HeightReporter({required this.onHeight, super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightReporter(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightReporter renderObject,
  ) => renderObject.onHeight = onHeight;
}

class _RenderHeightReporter extends RenderProxyBox {
  _RenderHeightReporter(this.onHeight);

  ValueChanged<double> onHeight;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _reported) return;
    _reported = height;
    SchedulerBinding.instance.addPostFrameCallback((_) => onHeight(height));
  }
}

/// Close at the top left and Edit at the top right, as Calendar's event and
/// a Material top app bar (D94).
/// The 48pt tap target around a 44pt bar button.
const _targetPad = (AppSizes.minTarget - AppSizes.barButton) / 2;

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.ink,
    required this.onClose,
    required this.onEdit,
  });

  final Color ink;
  final VoidCallback onClose;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final fill = ink.withValues(alpha: AppColors.barFillAlpha);
    // Inset like the system's bars, with room before the header (D97).
    // iOS's Edit is a word on a capsule, which pads only its height.
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.m - _targetPad,
        0,
        ios ? AppSpacing.m : AppSpacing.m - _targetPad,
        AppSpacing.m,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          BarCloseButton(
            label: strings.closeButton,
            onPressed: onClose,
            color: ink,
            fill: fill,
          ),
          BarEditButton(
            label: strings.cardActionEdit,
            icon: CardAction.edit.icon,
            onPressed: onEdit,
            color: ink,
            fill: fill,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.card, required this.palette});

  final CardView card;
  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    final words = CardWords.of(context);
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      child: Row(
        children: [
          ExcludeSemantics(
            child: FaceSphere(
              initials: CardWords.initials(card.names),
              photo: card.photo,
              colors: CardPalette.of(card.color).sphere(brightness),
              size: AppSizes.sphereMin,
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  // The whole name, however long (FR-005, D87).
                  child: FittedName(
                    words.names(card),
                    style: DefaultTextStyle.of(context).style
                        .merge(AppText.of(context).screenTitle)
                        .copyWith(color: palette.ink),
                  ),
                ),
                Text(
                  words.meaning(card),
                  style: AppText.of(context).cardMeaning
                      .copyWith(color: palette.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The header, dates and notes: the detail's only scroll view (FR-003).
class _Body extends StatelessWidget {
  const _Body({required this.state, required this.palette, required this.top});

  final CardDetailState state;
  final _Palette palette;

  /// Room above the content for the status bar and the bar.
  final double top;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final several = state.card.names.length > 1;
    return ListView(
      // A pull down at the top closes the detail instead (story 1.2).
      physics: const DetailScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.l,
        top,
        AppSpacing.l,
        AppSpacing.l,
      ),
      children: [
        _Header(card: state.card, palette: palette),
        _Heading(strings.detailDates, color: palette.secondary),
        for (final date in state.dates) _DateRow(card: date, palette: palette),
        if (state.notes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.l),
          _Heading(strings.detailNotes, color: palette.secondary),
          for (final PersonNotes(:name, :notes) in state.notes) ...[
            if (several)
              Text(
                name,
                style: AppText.of(context).cardDetail
                    .copyWith(color: palette.ink),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.m),
              child: Text(
                notes,
                style: AppText.of(context).body.copyWith(color: palette.ink),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: AppText.of(context).cardDetail.copyWith(color: color),
      ),
    ),
  );
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.card, required this.palette});

  final CardView card;
  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    final words = CardWords.of(context);
    final page = Theme.of(context).scaffoldBackgroundColor;
    return Semantics(
      label: words.sentence(card),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.m),
        child: Row(
          children: [
            DateTile(
              month: words.tileMonth(card.on),
              day: words.tileDay(card.on),
              fill: Color.lerp(palette.fill, page, AppDepth.tile)!,
              ink: palette.ink,
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    words.meaning(card),
                    style: AppText.of(context).cardMeaning
                        .copyWith(color: palette.ink),
                  ),
                  Text(
                    '${words.countdown(card.daysAway)} · ${words.detail(card)}',
                    style: AppText.of(context).cardDetail
                        .copyWith(color: palette.secondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
