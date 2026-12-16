import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// One 48pt-tall control: dots up to seven cards, "3 of 48" beyond. A tap
/// left of the active dot goes back a card, right goes forward (D28, D57,
/// D72); with [onJump], a tap on the counter opens the month jump instead
/// (spec 011 story 2).
class PageDots extends StatelessWidget {
  const PageDots({
    required this.count,
    required this.index,
    this.onPrevious,
    this.onNext,
    this.onJump,
    super.key,
  });

  final int count;
  final int index;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onJump;

  static const _pitch = AppSizes.dot + AppSpacing.s;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    final inactive = Color.lerp(
      theme.scaffoldBackgroundColor,
      ink,
      AppDepth.inactiveDot,
    )!;
    final counter = count > AppSizes.maxDots;
    final hasPrevious = index > 0;
    final hasNext = index < count - 1;
    final jump = counter ? onJump : null;

    return Semantics(
      container: true,
      label: strings.pageDotsLabel(index + 1, count),
      onDecrease: hasPrevious ? onPrevious : null,
      onIncrease: hasNext ? onNext : null,
      button: jump != null,
      hint: jump == null ? null : strings.jumpToMonth,
      onTap: jump,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            final rowWidth = count * AppSizes.dot + (count - 1) * AppSpacing.s;
            final activeX = counter
                ? box.maxWidth / 2
                : (box.maxWidth - rowWidth) / 2 +
                      index * _pitch +
                      AppSizes.dot / 2;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                if (jump != null) {
                  jump();
                } else if (details.localPosition.dx < activeX) {
                  if (hasPrevious) onPrevious?.call();
                } else if (hasNext) {
                  onNext?.call();
                }
              },
              child: SizedBox(
                height: AppSizes.dotsHeight,
                child: Center(
                  child: counter
                      ? Text(
                          strings.pageCounter(index + 1, count),
                          style: AppText.of(context).cardDetail
                              .copyWith(color: ink),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: AppSpacing.s,
                          children: [
                            for (var i = 0; i < count; i++)
                              SizedBox.square(
                                dimension: AppSizes.dot,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: i == index ? ink : inactive,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
