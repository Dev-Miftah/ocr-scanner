import 'package:meta/meta.dart';

enum PageSegmentation { auto, singleColumn, singleBlock, sparseText, singleLine }

@immutable
final class OcrOptions {
  const new({
    this.segmentation = PageSegmentation.auto,
    this.dpi = 300,
    this.preserveInterwordSpaces = false,
    this.variables = const {},
  });

  final PageSegmentation segmentation;
  final int dpi;
  final bool preserveInterwordSpaces;
  final Map<String, String> variables;
}

@immutable
final class OcrRequest {
  const new({required this.models, this.options = const OcrOptions()});

  // Model ids relative to the tessdata directory, e.g. ['eng', 'best/ben', 'script/Bengali'].
  final List<String> models;
  final OcrOptions options;

  String get languageSpec => models.join('+');
}

@immutable
final class OsdResult {
  const new({
    required this.rotationDegrees,
    required this.orientationConfidence,
    required this.script,
    required this.scriptConfidence,
  });

  // Clockwise rotation to apply so the page reads upright.
  final int rotationDegrees;
  final double orientationConfidence;
  final String script;
  final double scriptConfidence;

  // Tesseract's documentation treats orientation confidence above ~2 as reliable.
  bool get isOrientationReliable => orientationConfidence >= 2;
}
