import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Month over day (D02).
class DateTile extends StatelessWidget {
  const DateTile({
    required this.month,
    required this.day,
    required this.fill,
    required this.ink,
    super.key,
  });

  final String month;
  final String day;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: const BorderRadius.all(AppRadii.tile),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              month,
              style: AppText.of(context).dateTileMonth.copyWith(color: ink),
            ),
            Text(
              day,
              style: AppText.of(context).dateTileDay.copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
  }
}
