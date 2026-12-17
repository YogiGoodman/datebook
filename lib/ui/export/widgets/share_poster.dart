import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/themes/app_typography.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:datebook/ui/core/ui/fitted_name.dart';
import 'package:material_ui/material_ui.dart';

/// The picture Share sends: the card's colour edge to edge, the face in
/// rings, the name and one line, in the light colours whatever the theme
/// (D124).
class SharePoster extends StatelessWidget {
  const SharePoster({required this.card, super.key});

  final CardView card;

  @override
  Widget build(BuildContext context) {
    final words = CardWords.of(context);
    final swatch = CardPalette.of(card.color);
    final fill = swatch.fill(Brightness.light);
    final ink = swatch.ink(Brightness.light);
    final quiet = card.kind == OccasionKind.memorial;
    final names = words.names(card);
    final nameStyle = DefaultTextStyle.of(context).style
        .merge(AppText.of(context).cardName)
        .copyWith(fontSize: AppSizes.shareName, color: ink);
    final room = AppSizes.shareWidth - 2 * AppSpacing.xl;
    final nameSize = fittedSize(
      names,
      nameStyle,
      room,
      TextScaler.noScaling,
      Directionality.of(context),
    );

    return SizedBox(
      width: AppSizes.shareWidth,
      height: AppSizes.shareHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.3),
            radius: 1.1,
            colors: [
              Color.lerp(fill, Colors.white, AppDepth.shareGlow)!,
              fill,
              Color.lerp(fill, ink, AppDepth.shareEdge)!,
            ],
            stops: const [0, 0.6, 1],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.l,
            AppSpacing.xl,
            AppSpacing.l,
          ),
          child: Column(
            children: [
              const Spacer(),
              CustomPaint(
                painter: _Rings(
                  count: quiet ? 1 : AppSizes.shareRings,
                  ink: ink,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(
                      alpha: AppDepth.shareSphereRing,
                    ),
                    boxShadow: AppShadows.card,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.shareSphereRing),
                    child: FaceSphere(
                      initials: CardWords.initials(card.names),
                      photo: card.photo,
                      colors: swatch.sphere(Brightness.light),
                      size: AppSizes.shareSphere,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                names,
                textAlign: TextAlign.center,
                maxLines: AppSizes.nameLines,
                overflow: TextOverflow.ellipsis,
                style: nameStyle.copyWith(fontSize: nameSize),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                words.shareLine(card),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.of(context).cardMeaning.copyWith(
                  fontSize: AppSizes.shareLine,
                  fontWeight: FontWeight.w600,
                  color: ink.withValues(alpha: AppColors.secondaryInkAlpha),
                ),
              ),
              const Spacer(),
              Text(
                AppLocalizations.of(context).appTitle,
                style: AppText.of(context).cardDetail.copyWith(
                  fontSize: AppSizes.shareMark,
                  letterSpacing: AppSizes.shareMarkTracking,
                  color: ink.withValues(alpha: AppDepth.shareMarkInk),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thin rings fading outwards from the face, drawn past its box.
class _Rings extends CustomPainter {
  const _Rings({required this.count, required this.ink});

  final int count;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    for (var i = 1; i <= count; i++) {
      canvas.drawCircle(
        centre,
        size.shortestSide / 2 + i * AppSizes.shareRingStep,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.shareRing
          ..color = ink.withValues(alpha: AppDepth.shareRingInk / i),
      );
    }
  }

  @override
  bool shouldRepaint(_Rings old) => old.count != count || old.ink != ink;
}
