import 'dart:math' as math;

import 'package:meta/meta.dart';

@immutable
final class OcrBox {
  const new(this.left, this.top, this.width, this.height);

  factory fromJson(List<dynamic> json) =>
      OcrBox(json[0] as int, json[1] as int, json[2] as int, json[3] as int);

  factory union(Iterable<OcrBox> boxes) {
    var left = 1 << 30;
    var top = 1 << 30;
    var right = 0;
    var bottom = 0;
    for (final b in boxes) {
      left = math.min(left, b.left);
      top = math.min(top, b.top);
      right = math.max(right, b.right);
      bottom = math.max(bottom, b.bottom);
    }
    return OcrBox(left, top, math.max(0, right - left), math.max(0, bottom - top));
  }

  final int left;
  final int top;
  final int width;
  final int height;

  int get right => left + width;
  int get bottom => top + height;

  OcrBox scaled(double factor) => OcrBox(
    (left * factor).round(),
    (top * factor).round(),
    (width * factor).round(),
    (height * factor).round(),
  );

  List<int> toJson() => [left, top, width, height];

  @override
  bool operator ==(Object other) =>
      other is OcrBox &&
      other.left == left &&
      other.top == top &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(left, top, width, height);

  @override
  String toString() => 'OcrBox($left, $top, $width x $height)';
}

@immutable
final class OcrWord {
  const new({
    required this.text,
    required this.box,
    required this.confidence,
    required this.block,
    required this.paragraph,
    required this.line,
  });

  factory fromJson(Map<String, dynamic> json) => OcrWord(
    text: json['t'] as String,
    box: OcrBox.fromJson(json['b'] as List<dynamic>),
    confidence: (json['c'] as num).toDouble(),
    block: json['k'] as int,
    paragraph: json['p'] as int,
    line: json['l'] as int,
  );

  final String text;
  final OcrBox box;

  // 0..100 as reported by Tesseract.
  final double confidence;
  final int block;
  final int paragraph;
  final int line;

  OcrWord copyWith({OcrBox? box}) => OcrWord(
    text: text,
    box: box ?? this.box,
    confidence: confidence,
    block: block,
    paragraph: paragraph,
    line: line,
  );

  Map<String, dynamic> toJson() => {
    't': text,
    'b': box.toJson(),
    'c': double.parse(confidence.toStringAsFixed(1)),
    'k': block,
    'p': paragraph,
    'l': line,
  };
}

@immutable
final class OcrLine {
  const new(this.words);

  final List<OcrWord> words;

  OcrBox get box => OcrBox.union(words.map((w) => w.box));
  String get text => words.map((w) => w.text).join(' ');
}

@immutable
final class OcrPageResult {
  const new({
    required this.text,
    required this.words,
    required this.meanConfidence,
    required this.imageWidth,
    required this.imageHeight,
    required this.models,
    required this.engine,
    this.elapsed = Duration.zero,
  });

  factory fromJson(Map<String, dynamic> json) => OcrPageResult(
    text: json['text'] as String,
    words: [
      for (final w in json['words'] as List<dynamic>) OcrWord.fromJson(w as Map<String, dynamic>),
    ],
    meanConfidence: (json['meanConfidence'] as num).toDouble(),
    imageWidth: json['width'] as int,
    imageHeight: json['height'] as int,
    models: [for (final m in json['models'] as List<dynamic>) m as String],
    engine: json['engine'] as String,
    elapsed: Duration(milliseconds: json['elapsedMs'] as int? ?? 0),
  );

  static const empty = OcrPageResult(
    text: '',
    words: [],
    meanConfidence: 0,
    imageWidth: 0,
    imageHeight: 0,
    models: [],
    engine: '',
  );

  final String text;
  final List<OcrWord> words;
  final double meanConfidence;
  final int imageWidth;
  final int imageHeight;
  final List<String> models;
  final String engine;
  final Duration elapsed;

  bool get isEmpty => text.trim().isEmpty;

  // Maps word boxes from an upscaled OCR input back to the displayed image.
  OcrPageResult scaled(double factor, {required int imageWidth, required int imageHeight}) =>
      OcrPageResult(
        text: text,
        words: [for (final w in words) w.copyWith(box: w.box.scaled(factor))],
        meanConfidence: meanConfidence,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        models: models,
        engine: engine,
        elapsed: elapsed,
      );

  OcrPageResult copyWith({String? text, Duration? elapsed}) => OcrPageResult(
    text: text ?? this.text,
    words: words,
    meanConfidence: meanConfidence,
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    models: models,
    engine: engine,
    elapsed: elapsed ?? this.elapsed,
  );

  List<OcrLine> get lines {
    final result = <OcrLine>[];
    var current = <OcrWord>[];
    (int, int, int)? key;
    for (final word in words) {
      final k = (word.block, word.paragraph, word.line);
      if (key != null && k != key) {
        result.add(OcrLine(current));
        current = [];
      }
      key = k;
      current.add(word);
    }
    if (current.isNotEmpty) result.add(OcrLine(current));
    return result;
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    'words': [for (final w in words) w.toJson()],
    'meanConfidence': meanConfidence,
    'width': imageWidth,
    'height': imageHeight,
    'models': models,
    'engine': engine,
    'elapsedMs': elapsed.inMilliseconds,
  };
}
