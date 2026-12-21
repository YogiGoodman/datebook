import 'package:datebook/domain/models/occasion.dart';
import 'package:material_ui/material_ui.dart';

/// The glyph that says what kind of date a card is, at a glance: a balloon
/// for a birthday, a heart for an anniversary, a sprig for "In memory" and
/// a sparkle for any other day (D133). Decorative: the card's words and its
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
    child: CustomPaint(
      size: Size.square(size),
      painter: KindIconPainter(kind: kind, color: color),
    ),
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
        canvas
          ..drawOval(
            Rect.fromCenter(center: const Offset(12, 9), width: 14, height: 15),
            fill,
          )
          ..drawPath(
            Path()
              ..moveTo(10.6, 17.2)
              ..lineTo(13.4, 17.2)
              ..lineTo(12.6, 18.8)
              ..lineTo(11.4, 18.8)
              ..close(),
            fill,
          )
          ..drawPath(
            Path()
              ..moveTo(12, 19)
              ..quadraticBezierTo(10.8, 20.6, 12.4, 22.4),
            line,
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
