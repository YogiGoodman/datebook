import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/all_dates/view_models/all_dates_view_model.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every coming date by month, as people (spec 016, D115). Pops with the
/// occasion id of the row tapped.
class AllDatesSheet extends ConsumerWidget {
  const AllDatesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(allDatesViewModelProvider) ?? const [];
    final words = CardWords.of(context);
    final apple = Theme.of(context).platform == TargetPlatform.iOS;
    return CupertinoUserInterfaceLevel(
      data: CupertinoUserInterfaceLevelData.elevated,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: FormColors.sheet(context),
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  onClose: () => unawaited(Navigator.of(context).maybePop()),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.m,
                      AppSpacing.s,
                      AppSpacing.m,
                      AppSpacing.l + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: sections.length,
                    itemBuilder: (context, i) {
                      final (:month, :cards) = sections[i];
                      final heading = words.yearMonth(month);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.l),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.s,
                              ),
                              child: GroupHeader(
                                apple ? heading.toUpperCase() : heading,
                              ),
                            ),
                            FieldGroup(
                              children: [
                                for (final card in cards)
                                  _DateRow(
                                    card: card,
                                    onTap: () =>
                                        Navigator.of(context)
                                            .pop(card.occasionId),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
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

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal:
            AppSpacing.m - (AppSizes.minTarget - AppSizes.barButton) / 2,
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppSizes.minTarget,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: BarCloseButton(
                label: strings.closeButton,
                onPressed: onClose,
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                strings.allDatesButton,
                textAlign: TextAlign.center,
                style: AppText.of(context).sheetTitle,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.minTarget),
        ],
      ),
    );
  }
}

/// A person, what the date means and when, and how far away it is in a
/// capsule of the card's colour (story 1.3).
class _DateRow extends StatelessWidget {
  const _DateRow({required this.card, required this.onTap});

  final CardView card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final words = CardWords.of(context);
    final theme = Theme.of(context);
    final apple = theme.platform == TargetPlatform.iOS;
    final title = Text(
      words.names(card),
      style: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
    );
    final subtitle = Text(
      words.allDatesLine(card),
      style: theme.textTheme.bodyMedium!.copyWith(
        color: FormColors.secondary(context),
      ),
    );
    final faces = _Faces(card: card);
    final Widget capsule = _Countdown(card: card);
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >=
        AppSizes.allDatesStackScale;
    final Widget lines = stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [subtitle, capsule],
          )
        : subtitle;
    final trailing = stacked ? null : capsule;
    return Semantics(
      container: true,
      button: true,
      label: words.sentence(card),
      onTap: onTap,
      excludeSemantics: true,
      child: apple
          ? CupertinoListTile(
              leading: faces,
              leadingSize: AppSizes.allDatesFace,
              title: _Wrapping(title),
              subtitle: _Wrapping(lines),
              trailing: trailing,
              onTap: onTap,
            )
          : ListTile(
              leading: faces,
              title: title,
              subtitle: lines,
              trailing: trailing,
              onTap: onTap,
            ),
    );
  }
}

/// The face ringed in the card's colour; a couple's two faces overlap, as
/// in a circle's folder (D107).
class _Faces extends StatelessWidget {
  const _Faces({required this.card});

  final CardView card;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final palette = CardPalette.of(card.color);
    final sphere = palette.sphere(brightness);
    // The sphere's stronger end, so the ring stands off the group in both themes.
    final ring = brightness == Brightness.dark ? sphere.first : sphere.last;
    Widget face(List<String> names, double size, {String? photo}) =>
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: ring,
              width: AppSizes.allDatesRing,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          ),
          child: FaceSphere(
            initials: CardWords.initials(names),
            photo: photo,
            colors: sphere,
            size: size,
          ),
        );
    const box = AppSizes.allDatesFace - 2 * AppSizes.allDatesRing;
    if (card.names.length < 2) {
      return SizedBox.square(
        dimension: AppSizes.allDatesFace,
        child: Center(child: face(card.names, box, photo: card.photo)),
      );
    }
    const small = box * AppSizes.allDatesCoupleFace;
    return SizedBox.square(
      dimension: AppSizes.allDatesFace,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.allDatesRing),
        child: Stack(
          children: [
            PositionedDirectional(
              top: 0,
              start: 0,
              child: face([card.names.first], small),
            ),
            PositionedDirectional(
              bottom: 0,
              end: 0,
              child: face([card.names[1]], small),
            ),
          ],
        ),
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.card});

  final CardView card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = CardPalette.of(card.color);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: palette.fill(theme.brightness),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s + AppSpacing.xs,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          CardWords.of(context).shortCountdown(card.daysAway),
          style: theme.textTheme.labelLarge!.copyWith(
            color: palette.ink(theme.brightness),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Lets a `CupertinoListTile`'s one-line text wrap at large sizes.
class _Wrapping extends StatelessWidget {
  const _Wrapping(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      DefaultTextStyle(style: DefaultTextStyle.of(context).style, child: child);
}
