import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/all_dates/view_models/all_dates_view_model.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/date_stack.dart';
import 'package:datebook/ui/core/ui/form_rows.dart';
import 'package:datebook/ui/core/ui/stack_entering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every coming date by month, shown in place of Coming up's cards when
/// the bar's toggle is on (spec 016, D115, D121).
class AllDatesView extends ConsumerWidget {
  const AllDatesView({this.entering, super.key});

  /// Drives each month's open card sliding into place (D122).
  final Animation<double>? entering;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AllDatesList(
    sections: ref.watch(allDatesViewModelProvider) ?? const [],
    entering: entering,
  );
}

/// Each month's name and count over its cards as a stack: every card shows
/// its face, name and countdown, and the open one shows whole with its date.
class AllDatesList extends StatefulWidget {
  const AllDatesList({required this.sections, this.entering, super.key});

  final List<MonthSection> sections;
  final Animation<double>? entering;

  @override
  State<AllDatesList> createState() => _AllDatesListState();
}

class _AllDatesListState extends State<AllDatesList> {
  /// Each month's open card, by the month's first day; a month not here
  /// opens its last.
  final _open = <LocalDate, String>{};

  @override
  Widget build(BuildContext context) {
    final sections = widget.sections;
    final strings = AppLocalizations.of(context);
    final words = CardWords.of(context);
    final theme = Theme.of(context);
    final firstYear = sections.isEmpty ? 0 : sections.first.month.year;
    // Every month's countdown pills share one width (D133).
    final everyCard = [for (final section in sections) ...section.cards];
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
              Builder(
                builder: (context) {
                  final open = cards.any((c) => c.occasionId == _open[month])
                      ? _open[month]!
                      : DateStack.firstOpen(cards);
                  return DateStack(
                    cards: cards,
                    pillsFrom: everyCard,
                    open: open,
                    onTap: (card) =>
                        setState(() => _open[month] = card.occasionId),
                    wrapSlot: (card, child) => card.occasionId == open
                        ? StackEntering(
                            animation: widget.entering,
                            index: i,
                            peeks: 1,
                            child: child,
                          )
                        : child,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
