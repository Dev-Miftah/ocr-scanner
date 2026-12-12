import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';

// Draws the page image with each recognised word framed; low-confidence words are filled.
class WordBoxOverlay extends StatelessWidget {
  const new({
    required this.image,
    required this.result,
    this.showBoxes = true,
    this.lowConfidenceThreshold = 60,
    this.onWordTap,
    super.key,
  });

  final ImageProvider image;
  final OcrPageResult result;
  final bool showBoxes;
  final double lowConfidenceThreshold;
  final ValueChanged<OcrWord>? onWordTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = result.imageWidth.toDouble();
    final height = result.imageHeight.toDouble();
    if (width <= 0 || height <= 0) return Image(image: image, fit: BoxFit.contain);

    return FittedBox(
      child: SizedBox(
        width: width,
        height: height,
        child: GestureDetector(
          onTapUp: onWordTap == null ? null : (d) => _hitTest(d.localPosition),
          child: CustomPaint(
            foregroundPainter: showBoxes
                ? _WordBoxPainter(
                    words: result.words,
                    threshold: lowConfidenceThreshold,
                    normal: scheme.primary,
                    low: scheme.error,
                  )
                : null,
            child: Image(image: image, fit: BoxFit.fill, width: width, height: height),
          ),
        ),
      ),
    );
  }

  void _hitTest(Offset position) {
    for (final word in result.words) {
      final b = word.box;
      final rect = Rect.fromLTWH(
        b.left.toDouble(),
        b.top.toDouble(),
        b.width.toDouble(),
        b.height.toDouble(),
      );
      if (rect.inflate(4).contains(position)) {
        onWordTap!(word);
        return;
      }
    }
  }
}

class _WordBoxPainter extends CustomPainter {
  new({required this.words, required this.threshold, required this.normal, required this.low});

  final List<OcrWord> words;
  final double threshold;
  final Color normal;
  final Color low;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = (size.shortestSide / 400).clamp(1.0, 6.0);
    final normalPaint = Paint()
      ..color = normal.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final lowStroke = Paint()
      ..color = low
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final lowFill = Paint()..color = low.withValues(alpha: 0.18);

    for (final word in words) {
      final b = word.box;
      final rect = Rect.fromLTWH(
        b.left.toDouble(),
        b.top.toDouble(),
        b.width.toDouble(),
        b.height.toDouble(),
      );
      if (word.confidence < threshold) {
        canvas
          ..drawRect(rect, lowFill)
          ..drawRect(rect, lowStroke);
      } else {
        canvas.drawRect(rect, normalPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_WordBoxPainter old) =>
      old.words != words || old.threshold != threshold || old.normal != normal || old.low != low;
}
