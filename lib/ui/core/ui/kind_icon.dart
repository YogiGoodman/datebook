import 'package:datebook/domain/models/occasion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Kinds drawn as a full-colour Fluent emoji rather than a glyph in the
/// card's ink (D133).
const kindEmoji = {OccasionKind.birthday: 'assets/kinds/cake.png'};

/// The icon that says what kind of date a card is, at a glance: the cake
/// emoji for a birthday, and a heart for an anniversary, a sprig for "In
/// memory" and a sparkle for any other day in the card's ink (D133). Decorative: the card's words and its
/// spoken sentence already name the kind.
class KindIcon extends StatelessWidget {
  const KindIcon({
    required this.kind,
    required this.color,
    required this.size,
    super.key,
  });

  final OccasionKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: switch (kindEmoji[kind]) {
      // An emoji reads smaller than a solid glyph, so it is drawn larger.
      final asset? => Image.asset(
        asset,
        width: size * AppSizes.kindEmojiScale,
        height: size * AppSizes.kindEmojiScale,
        filterQuality: FilterQuality.medium,
      ),
      null => CustomPaint(
        size: Size.square(size),
        painter: KindIconPainter(kind: kind, color: color),
      ),
    },
  );
}

/// Draws [kind]'s glyph on a 24-unit grid scaled to the canvas.
class KindIconPainter extends CustomPainter {
  const KindIconPainter({required this.kind, required this.color});

  final OccasionKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    switch (kind) {
      case OccasionKind.birthday:
        // A two-tier cake with one candle and its flame.
        canvas
          ..drawRRect(
            RRect.fromLTRBR(3, 14, 21, 21.5, const Radius.circular(1.6)),
            fill,
          )
          ..drawRRect(
            RRect.fromLTRBR(5.5, 9, 18.5, 13, const Radius.circular(1.3)),
            fill,
          )
          ..drawRect(const Rect.fromLTRB(10.8, 5.2, 13.2, 8.4), fill)
          ..drawPath(
            Path()
              ..moveTo(12, 0.4)
              ..quadraticBezierTo(15, 3, 12, 4.6)
              ..quadraticBezierTo(9, 3, 12, 0.4)
              ..close(),
            fill,
          );
      case OccasionKind.anniversary:
        canvas.drawPath(
          Path()
            ..moveTo(12, 21)
            ..cubicTo(12, 21, 4.5, 16.4, 2.4, 11.8)
            ..cubicTo(1, 8.6, 3, 5, 6.6, 5)
            ..cubicTo(8.8, 5, 10.2, 6.2, 12, 8.2)
            ..cubicTo(13.8, 6.2, 15.2, 5, 17.4, 5)
            ..cubicTo(21, 5, 23, 8.6, 21.6, 11.8)
            ..cubicTo(19.5, 16.4, 12, 21, 12, 21)
            ..close(),
          fill,
        );
      case OccasionKind.memorial:
        canvas
          ..drawLine(const Offset(12, 21.5), const Offset(12, 10), line)
          ..drawPath(
            Path()
              ..moveTo(12, 14)
              ..cubicTo(8, 14, 5.6, 11.4, 5.4, 7.6)
              ..cubicTo(9.4, 7.6, 12, 10, 12, 14)
              ..close(),
            fill,
          )
          ..drawPath(
            Path()
              ..moveTo(12, 11)
              ..cubicTo(12, 7, 14.4, 3.6, 18.6, 3.4)
              ..cubicTo(18.6, 7.4, 16, 11, 12, 11)
              ..close(),
            fill,
          );
      case OccasionKind.other:
        canvas.drawPath(
          Path()
            ..moveTo(12, 2)
            ..lineTo(14.2, 8.6)
            ..lineTo(21, 11)
            ..lineTo(14.2, 13.4)
            ..lineTo(12, 20)
            ..lineTo(9.8, 13.4)
            ..lineTo(3, 11)
            ..lineTo(9.8, 8.6)
            ..close(),
          fill,
        );
    }
  }

  @override
  bool shouldRepaint(KindIconPainter old) =>
      old.kind != kind || old.color != color;
}
