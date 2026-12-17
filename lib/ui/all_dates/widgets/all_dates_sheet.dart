import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/all_dates/view_models/all_dates_view_model.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/date_stack.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every coming date by month (spec 016, D115). Each month shows one card
/// whole; a tap on another opens it in place, as Wallet does (D119).
class AllDatesSheet extends ConsumerWidget {
  const AllDatesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(allDatesViewModelProvider) ?? const [];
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
                Expanded(child: AllDatesList(sections: sections)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Each month's name and count over its cards as a stack: every card shows
/// its face, name and countdown, and the open one shows whole with its date.
class AllDatesList extends StatefulWidget {
  const AllDatesList({required this.sections, super.key});

  final List<MonthSection> sections;

  @override
  State<AllDatesList> createState() => _AllDatesListState();
}

class _AllDatesListState extends State<AllDatesList> {
  /// Each month's open card, by the month's first day; a month not here
  /// opens its soonest.
  final _open = <LocalDate, String>{};

  @override
  Widget build(BuildContext context) {
    final sections = widget.sections;
    final strings = AppLocalizations.of(context);
    final words = CardWords.of(context);
    final theme = Theme.of(context);
    final firstYear = sections.isEmpty ? 0 : sections.first.month.year;
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        AppSpacing.l + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: sections.length,
      itemBuilder: (context, i) {
        final (:month, :cards) = sections[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s,
                  vertical: AppSpacing.s,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          month.year == firstYear
                              ? words.monthName(month)
                              : words.yearMonth(month),
                          style: AppText.of(context).screenTitle,
                        ),
                      ),
                    ),
                    Text(
                      strings.allDatesMonthCount(cards.length),
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: FormColors.secondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              DateStack(
                cards: cards,
                open: cards.any((c) => c.occasionId == _open[month])
                    ? _open[month]!
                    : DateStack.firstOpen(cards),
                onTap: (card) => setState(() => _open[month] = card.occasionId),
              ),
            ],
          ),
        );
      },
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
