import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';

// Dims everything outside the document outline and strokes its edges. Coordinates are
// normalised, so the painter must cover exactly the image it describes.
class QuadOverlayPainter extends CustomPainter {
  const new({
    required this.quad,
    required this.color,
    this.scrim = const Color(0x66000000),
    this.handleRadius = 0,
    this.activeHandle,
  });

  final Quad? quad;
  final Color color;
  final Color scrim;
  final double handleRadius;
  final int? activeHandle;

  @override
  void paint(Canvas canvas, Size size) {
    final quad = this.quad;
    if (quad == null) return;
    final corners = [for (final p in quad.points) Offset(p.x * size.width, p.y * size.height)];
    final outline = Path()..addPolygon(corners, true);

    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addPath(outline, Offset.zero),
        Paint()..color = scrim,
      )
      ..drawPath(
        outline,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round,
      );

    if (handleRadius <= 0) return;
    for (var i = 0; i < corners.length; i++) {
      final active = i == activeHandle;
      canvas
        ..drawCircle(corners[i], handleRadius, Paint()..color = color.withValues(alpha: 0.35))
        ..drawCircle(
          corners[i],
          handleRadius,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = active ? 3.5 : 2,
        );
    }
  }

  @override
  bool shouldRepaint(QuadOverlayPainter old) =>
      old.quad != quad ||
      old.color != color ||
      old.scrim != scrim ||
      old.handleRadius != handleRadius ||
      old.activeHandle != activeHandle;
}
