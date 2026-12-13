import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/core/config/app_config.dart';

class AppLogo extends StatelessWidget {
  const new({this.size = 32, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: const CustomPaint(painter: LogoPainter()),
  );
}

enum LogoBackground { badge, circle, square, none }

// Drawn on a 100×100 grid. The launcher icon and splash PNGs are rendered from this painter
// (test/brand/render_brand_assets.dart), so every size matches the in-app logo.
class LogoPainter extends CustomPainter {
  const new({this.background = LogoBackground.badge, this.glyphScale = 1, this.monochrome = false});

  final LogoBackground background;
  final double glyphScale;
  final bool monochrome;

  static const gradientTop = Color(0xFF5582FF);
  static const gradientBottom = Color(0xFF1F40C4);

  static const _white = Color(0xFFFFFFFF);
  static const _bracket = Size(13, 13);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - side) / 2, (size.height - side) / 2)
      ..scale(side / 100);
    _paintBackground(canvas);
    canvas
      ..translate(50, 50)
      ..scale(glyphScale)
      ..translate(-50, -50);
    _paintBrackets(canvas);
    if (monochrome) {
      _paintMonochromePage(canvas);
    } else {
      _paintPage(canvas);
    }
    canvas.restore();
  }

  void _paintBackground(Canvas canvas) {
    const bounds = Rect.fromLTWH(0, 0, 100, 100);
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [gradientTop, gradientBottom],
      ).createShader(bounds);
    switch (background) {
      case LogoBackground.badge:
        canvas.drawRRect(RRect.fromRectAndRadius(bounds, const Radius.circular(23)), paint);
      case LogoBackground.circle:
        canvas.drawCircle(const Offset(50, 50), 50, paint);
      case LogoBackground.square:
        canvas.drawRect(bounds, paint);
      case LogoBackground.none:
        break;
    }
  }

  void _paintBrackets(Canvas canvas) {
    final paint = _stroke(_white, 5.5);
    final path = Path()
      ..moveTo(22, 22 + _bracket.height)
      ..lineTo(22, 27)
      ..arcToPoint(const Offset(27, 22), radius: const Radius.circular(5))
      ..lineTo(22 + _bracket.width, 22);
    for (final (dx, dy) in const [(1.0, 1.0), (-1.0, 1.0), (1.0, -1.0), (-1.0, -1.0)]) {
      canvas
        ..save()
        ..translate(50, 50)
        ..scale(dx, dy)
        ..translate(-50, -50)
        ..drawPath(path, paint)
        ..restore();
    }
  }

  void _paintPage(Canvas canvas) {
    canvas.drawRRect(_page, Paint()..color = _white);
    final text = _stroke(AppConfig.brandColor, 3.6);
    for (final (y, end) in _lines) {
      canvas.drawLine(Offset(39, y), Offset(end, y), text);
    }
    // The glow only reads as light on the white page; over the blue it turns muddy.
    canvas
      ..save()
      ..clipRRect(_page)
      ..drawLine(_scanStart, _scanEnd, _stroke(AppConfig.accentColor.withValues(alpha: 0.28), 10))
      ..restore()
      ..drawLine(_scanStart, _scanEnd, _stroke(AppConfig.accentColor, 4));
  }

  // Android themed icons are a single colour, so the page becomes an outline.
  void _paintMonochromePage(Canvas canvas) {
    canvas.drawRRect(_page.deflate(1.5), _stroke(_white, 3));
    final text = _stroke(_white, 3.2);
    for (final (y, end) in _lines) {
      canvas.drawLine(Offset(39, y), Offset(end, y), text);
    }
    canvas.drawLine(_scanStart, _scanEnd, _stroke(_white, 4));
  }

  static final _page = RRect.fromLTRBR(34, 29, 66, 71, const Radius.circular(4.5));
  static const _lines = [(37.0, 61.0), (44.0, 61.0), (59.0, 61.0), (66.0, 53.0)];
  static const _scanStart = Offset(27, 51.5);
  static const _scanEnd = Offset(73, 51.5);

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  @override
  bool shouldRepaint(LogoPainter oldDelegate) =>
      oldDelegate.background != background ||
      oldDelegate.glyphScale != glyphScale ||
      oldDelegate.monochrome != monochrome;
}
