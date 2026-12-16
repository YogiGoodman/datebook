import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_surface.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/circle_mark.dart';
import 'package:datebook/ui/core/ui/date_tile.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/fitted_name.dart';
import 'package:datebook/ui/core/ui/name_room.dart';
import 'package:material_ui/material_ui.dart';

/// The person card: header, sphere, name and footer
/// ([the card](../../../../docs/reference/ux-decision-log.md#the-card)).
/// Semantics live on the pager's page, so the card itself is excluded.
class DateCard extends StatelessWidget {
  const DateCard({
    required this.card,
    this.depthMix = 0,
    this.pressed = false,
    this.focused = false,
    this.sideBySide = false,
    this.scrollController,
    this.physics,
    this.inPile = false,
    this.onCircle,
    super.key,
  });

  final CardView card;

  /// 0 is the card's own colour, 1 the page colour (D55, D80).
  final double depthMix;
  final bool pressed;
  final bool focused;

  /// Under 480pt tall: sphere and name left, date right.
  final bool sideBySide;
  final ScrollController? scrollController;
  final ScrollPhysics? physics;

  /// In a circle's pile, where only the top edge may show: the header
  /// names the person with a small sphere in place of the circle mark,
  /// which the circle already says (D41).
  final bool inPile;

  /// A tap on the circle mark (D109).
  final VoidCallback? onCircle;

  @override
  Widget build(BuildContext context) {
    final words = CardWords.of(context);
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final page = theme.scaffoldBackgroundColor;
    final swatch = CardPalette.of(card.color);
    final fill = Color.lerp(swatch.fill(brightness), page, depthMix)!;
    final ink = swatch.ink(brightness);
    final secondary = MediaQuery.highContrastOf(context)
        ? ink
        : ink.withValues(alpha: AppColors.secondaryInkAlpha);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final sphereSize = (AppSizes.sphere / textScale).clamp(
      AppSizes.sphereMin,
      AppSizes.sphere,
    );

    final circleLabel = inPile ? null : words.circleLabel(card);
    final header = Row(
      children: [
        Expanded(
          child: Text(
            words.countdown(card.daysAway),
            style: AppText.of(context).cardDetail.copyWith(color: ink),
          ),
        ),
        if (inPile) ...[
          Flexible(
            flex: 2,
            child: Text(
              words.names(card),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: AppText.of(context).cardMeaning.copyWith(color: ink),
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          FaceSphere(
            initials: CardWords.initials(card.names),
            photo: card.photo,
            colors: swatch.sphere(brightness),
            size: AppSizes.pileSphere,
          ),
        ],
        if (circleLabel != null)
          Flexible(
            child: CircleMarkLabel(
              label: circleLabel,
              dot: CardPalette.of(card.circles.first.color)
                  .sphere(brightness)
                  .first,
              ink: ink,
              onTap: onCircle,
            ),
          ),
      ],
    );
    FaceSphere sphereOf(double size) => FaceSphere(
      initials: CardWords.initials(card.names),
      photo: card.photo,
      colors: swatch.sphere(brightness),
      size: size,
    );
    final names = words.names(card);
    // Measured as drawn, so merged with the inherited style.
    final nameStyle = DefaultTextStyle.of(context).style
        .merge(AppText.of(context).cardName)
        .copyWith(color: ink);
    final footer = Row(
      children: [
        DateTile(
          month: words.tileMonth(card.on),
          day: words.tileDay(card.on),
          fill: Color.lerp(fill, page, AppDepth.tile)!,
          ink: ink,
        ),
        const SizedBox(width: AppSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                words.meaning(card),
                style: AppText.of(context).cardMeaning.copyWith(color: ink),
              ),
              Text(
                words.detail(card),
                style: AppText.of(context).cardDetail
                    .copyWith(color: secondary),
              ),
            ],
          ),
        ),
      ],
    );

    Widget sideBySideBody(double width) {
      // The name shares the left half with the smallest sphere.
      final room =
          (width - AppSpacing.m) / 2 - AppSizes.sphereMin - AppSpacing.m;
      final scaler = MediaQuery.textScalerOf(context);
      final fitted = fittedSize(
        names,
        nameStyle,
        room,
        scaler,
        Directionality.of(context),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          header,
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    sphereOf(AppSizes.sphereMin),
                    const SizedBox(width: AppSpacing.m),
                    Flexible(
                      child: Text(
                        names,
                        style: nameStyle.copyWith(fontSize: fitted),
                        maxLines: AppSizes.nameLines,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(child: footer),
            ],
          ),
        ],
      );
    }

    Widget stackedBody(double width, double height) {
      final scaler = MediaQuery.textScalerOf(context);
      final direction = Directionality.of(context);
      final fitted = nameStyle.copyWith(
        fontSize: fittedSize(names, nameStyle, width, scaler, direction),
      );
      return NameRoom(
        height: height,
        sphereMax: sphereSize,
        sphereMin: AppSizes.sphereMin,
        nameMinHeight:
            AppSizes.nameLines * lineHeight(fitted, scaler, direction),
        gaps: (AppSpacing.m, AppSpacing.m, AppSpacing.l),
        top: header,
        sphere: sphereOf,
        name: FittedName(
          names,
          style: nameStyle,
          center: true,
          fillHeight: true,
        ),
        bottom: footer,
      );
    }

    return ExcludeSemantics(
      child: CardSurface(
        fill: fill,
        ink: ink,
        pressed: pressed,
        focused: focused,
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            controller: scrollController,
            physics: physics,
            padding: const EdgeInsets.all(AppSpacing.l),
            child: sideBySide
                ? ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (box.maxHeight - 2 * AppSpacing.l).clamp(
                        0,
                        double.infinity,
                      ),
                    ),
                    child: IntrinsicHeight(
                      child: sideBySideBody(box.maxWidth - 2 * AppSpacing.l),
                    ),
                  )
                : stackedBody(
                    box.maxWidth - 2 * AppSpacing.l,
                    (box.maxHeight - 2 * AppSpacing.l).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
