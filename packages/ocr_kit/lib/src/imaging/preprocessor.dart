import 'dart:math' as math;

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:meta/meta.dart';
import 'package:ocr_kit/src/imaging/mat_convert.dart';
import 'package:ocr_kit/src/models/ocr_image.dart';

enum BinarizeMode { none, otsu, adaptive }

@immutable
final class PreprocessOptions {
  const new({
    this.grayscale = true,
    this.deskew = true,
    this.denoise = false,
    this.binarize = BinarizeMode.none,
    this.upscaleSmallText = true,
    this.removeFrames = true,
  });

  factory fromJson(Map<String, dynamic> json) => PreprocessOptions(
    grayscale: json['grayscale'] as bool? ?? true,
    deskew: json['deskew'] as bool? ?? true,
    denoise: json['denoise'] as bool? ?? false,
    binarize: BinarizeMode.values.asNameMap()[json['binarize']] ?? BinarizeMode.none,
    upscaleSmallText: json['upscale'] as bool? ?? true,
    removeFrames: json['frames'] as bool? ?? true,
  );

  static const none = PreprocessOptions(
    grayscale: false,
    deskew: false,
    upscaleSmallText: false,
    removeFrames: false,
  );
  static const standard = PreprocessOptions();
  static const aggressive = PreprocessOptions(denoise: true, binarize: BinarizeMode.adaptive);

  static const Map<String, PreprocessOptions> presets = {
    'none': none,
    'standard': standard,
    'aggressive': aggressive,
  };

  final bool grayscale;
  final bool deskew;
  final bool denoise;
  final BinarizeMode binarize;
  final bool upscaleSmallText;

  // Tesseract swallows text enclosed by a dark outline (rings, boxes, table borders).
  final bool removeFrames;

  PreprocessOptions copyWith({
    bool? grayscale,
    bool? deskew,
    bool? denoise,
    BinarizeMode? binarize,
    bool? upscaleSmallText,
    bool? removeFrames,
  }) => PreprocessOptions(
    grayscale: grayscale ?? this.grayscale,
    deskew: deskew ?? this.deskew,
    denoise: denoise ?? this.denoise,
    binarize: binarize ?? this.binarize,
    upscaleSmallText: upscaleSmallText ?? this.upscaleSmallText,
    removeFrames: removeFrames ?? this.removeFrames,
  );

  Map<String, dynamic> toJson() => {
    'grayscale': grayscale,
    'deskew': deskew,
    'denoise': denoise,
    'binarize': binarize.name,
    'upscale': upscaleSmallText,
    'frames': removeFrames,
  };

  @override
  bool operator ==(Object other) =>
      other is PreprocessOptions &&
      other.grayscale == grayscale &&
      other.deskew == deskew &&
      other.denoise == denoise &&
      other.binarize == binarize &&
      other.upscaleSmallText == upscaleSmallText &&
      other.removeFrames == removeFrames;

  @override
  int get hashCode =>
      Object.hash(grayscale, deskew, denoise, binarize, upscaleSmallText, removeFrames);
}

@immutable
final class PreprocessResult {
  const new(this.image, {this.deskewAngle = 0, this.scale = 1});

  final OcrImage image;

  // Degrees the content was rotated counter-clockwise to level the text lines.
  final double deskewAngle;

  // Factor applied to the input size; word boxes must be divided by it to map back.
  final double scale;
}

abstract final class Preprocessor {
  static const _targetGlyphHeight = 32.0;
  static const _minComponentArea = 8;
  static const _minFrameAreaRatio = 0.02;
  static const _maxFrameFill = 0.35;
  static const _minFrameGlyphs = 2.5;
  static const _maxInkShare = 0.35;
  static const _maxUpscale = 3.0;
  static const _minDeskewAngle = 0.3;

  static PreprocessResult run(OcrImage image, PreprocessOptions options) {
    var mat = matFromImage(image);
    final needsGray =
        options.grayscale ||
        options.binarize != BinarizeMode.none ||
        options.denoise ||
        options.removeFrames;
    if (needsGray) mat = _replace(mat, toGrayMat(mat));

    if (options.denoise) {
      mat = _replace(mat, cv.fastNlMeansDenoising(mat, h: 7));
    }

    var angle = 0.0;
    if (options.deskew) {
      angle = estimateSkew(mat);
      if (angle.abs() >= _minDeskewAngle) mat = _replace(mat, _rotate(mat, angle));
    }

    if (options.removeFrames) mat = _replace(mat, removeFrames(mat));

    var scale = 1.0;
    if (options.upscaleSmallText) {
      final glyph = estimateGlyphHeight(mat);
      if (glyph > 0 && glyph < _targetGlyphHeight * 0.75) {
        scale = math.min(_maxUpscale, _targetGlyphHeight / glyph);
        final size = ((mat.cols * scale).round(), (mat.rows * scale).round());
        mat = _replace(mat, cv.resize(mat, size, interpolation: cv.INTER_CUBIC));
      }
    }

    switch (options.binarize) {
      case BinarizeMode.none:
        break;
      case BinarizeMode.otsu:
        final (_, binary) = cv.threshold(mat, 0, 255, cv.THRESH_BINARY | cv.THRESH_OTSU);
        mat = _replace(mat, binary);
      case BinarizeMode.adaptive:
        final block = _oddBlockSize(mat.cols);
        mat = _replace(
          mat,
          cv.adaptiveThreshold(
            mat,
            255,
            cv.ADAPTIVE_THRESH_GAUSSIAN_C,
            cv.THRESH_BINARY,
            block,
            15,
          ),
        );
    }

    try {
      return PreprocessResult(imageFromMat(mat), deskewAngle: angle, scale: scale);
    } finally {
      mat.dispose();
    }
  }

  // Colour-preserving deskew, used to level the stored page image before OCR.
  static PreprocessResult deskew(OcrImage image) {
    final src = matFromImage(image);
    final gray = toGrayMat(src);
    final angle = estimateSkew(gray);
    gray.dispose();
    if (angle.abs() < _minDeskewAngle) {
      src.dispose();
      return PreprocessResult(image);
    }
    final rotated = _rotate(src, angle);
    try {
      return PreprocessResult(imageFromMat(rotated), deskewAngle: angle);
    } finally {
      src.dispose();
      rotated.dispose();
    }
  }

  // Median angle of line-shaped blobs after smearing text horizontally; range -45..45.
  @visibleForTesting
  static double estimateSkew(cv.Mat gray) {
    final g = gray.channels == 1 ? gray : toGrayMat(gray);
    final (_, inverted) = cv.threshold(g, 0, 255, cv.THRESH_BINARY_INV | cv.THRESH_OTSU);
    final kernelWidth = math.max(9, gray.cols ~/ 50);
    final kernel = cv.getStructuringElement(cv.MORPH_RECT, (kernelWidth, 3));
    final smeared = cv.dilate(inverted, kernel);
    final (contours, hierarchy) = cv.findContours(
      smeared,
      cv.RETR_EXTERNAL,
      cv.CHAIN_APPROX_SIMPLE,
    );

    final angles = <double>[];
    for (final contour in contours) {
      final rect = cv.minAreaRect(contour);
      final (w, h) = (rect.size.width, rect.size.height);
      final long = math.max(w, h);
      final short = math.min(w, h);
      if (short > 2 && long / short > 4 && long > gray.cols * 0.1) {
        // OpenCV's angle convention changed across versions; folding into -45..45 handles all of them.
        var a = rect.angle % 90;
        if (a > 45) a -= 90;
        angles.add(a);
      }
      rect.dispose();
    }
    if (!identical(g, gray)) g.dispose();
    for (final m in [inverted, kernel, smeared]) {
      m.dispose();
    }
    contours.dispose();
    hierarchy.dispose();
    if (angles.isEmpty) return 0;
    angles.sort();
    return angles[angles.length ~/ 2];
  }

  // Median height of character-sized connected components, in pixels.
  @visibleForTesting
  // A frame is a large, mostly empty ink shape that is clearly bigger than the text and
  // encloses at least one letter-sized shape (bold words often form a single blob). It is
  // painted over with the background tone; letters are kept.
  static cv.Mat removeFrames(cv.Mat gray) {
    final (_, ink) = cv.threshold(gray, inkThreshold(gray).toDouble(), 255, cv.THRESH_BINARY_INV);
    final labels = cv.Mat.empty();
    final stats = cv.Mat.empty();
    final centroids = cv.Mat.empty();
    try {
      final count = cv.connectedComponentsWithStats(
        ink,
        labels,
        stats,
        centroids,
        8,
        cv.MatType.CV_32S,
        cv.CCL_DEFAULT,
      );
      final boxes = [
        for (var i = 0; i < count; i++)
          (
            x: stats.at<int>(i, cv.CC_STAT_LEFT),
            y: stats.at<int>(i, cv.CC_STAT_TOP),
            w: stats.at<int>(i, cv.CC_STAT_WIDTH),
            h: stats.at<int>(i, cv.CC_STAT_HEIGHT),
            area: stats.at<int>(i, cv.CC_STAT_AREA),
          ),
      ];
      final heights = [
        for (var i = 1; i < count; i++)
          if (boxes[i].area >= _minComponentArea) boxes[i].h,
      ]..sort();
      if (heights.length < 3) return gray.clone();
      final glyph = heights[heights.length ~/ 2];

      final minFrameArea = gray.rows * gray.cols * _minFrameAreaRatio;
      final frames = <int>{};
      for (var i = 1; i < count; i++) {
        final f = boxes[i];
        final boxArea = f.w * f.h;
        if (boxArea < minFrameArea || f.area > boxArea * _maxFrameFill) continue;
        if (f.w < glyph * _minFrameGlyphs || f.h < glyph * _minFrameGlyphs) continue;
        for (var j = 1; j < count; j++) {
          final c = boxes[j];
          // Specks inside a large letter such as "O" must not turn it into a frame.
          if (j == i || c.area < _minComponentArea || c.h < glyph * 0.75) continue;
          if (c.x > f.x && c.y > f.y && c.x + c.w < f.x + f.w && c.y + c.h < f.y + f.h) {
            frames.add(i);
            break;
          }
        }
      }
      if (frames.isEmpty) return gray.clone();

      final mask = cv.Mat.zeros(gray.rows, gray.cols, cv.MatType.CV_8UC1);
      final maskData = mask.data;
      final labelData = labels.data.buffer.asInt32List(labels.data.offsetInBytes, labels.total);
      for (var p = 0; p < labelData.length; p++) {
        if (frames.contains(labelData[p])) maskData[p] = 255;
      }
      // Anti-aliased edges of the frame would otherwise survive as a faint outline.
      final kernel = cv.getStructuringElement(cv.MORPH_RECT, (5, 5));
      final grown = cv.dilate(mask, kernel);
      final paper = cv.bitwiseNOT(ink);
      final background = cv.mean(gray, mask: paper).val1;
      final out = gray.clone()..setTo(cv.Scalar.all(background), mask: grown);
      for (final m in [mask, kernel, grown, paper]) {
        m.dispose();
      }
      return out;
    } finally {
      for (final m in [ink, labels, stats, centroids]) {
        m.dispose();
      }
    }
  }

  // Ink is the darkest tone. Plain Otsu assumes two tones; photos often have three (ink, a
  // coloured background, white paper or highlights) and then split background from highlights.
  // If the "dark" side is implausibly large for ink, split that side again.
  static int inkThreshold(cv.Mat gray) {
    final histogram = List<int>.filled(256, 0);
    final continuous = gray.isContinuous ? gray : gray.clone();
    for (final v in continuous.data) {
      histogram[v]++;
    }
    if (!identical(continuous, gray)) continuous.dispose();

    final total = gray.rows * gray.cols;
    var threshold = _otsu(histogram, 255);
    for (var pass = 0; pass < 2; pass++) {
      var dark = 0;
      for (var v = 0; v <= threshold; v++) {
        dark += histogram[v];
      }
      if (dark <= total * _maxInkShare || threshold == 0) break;
      threshold = _otsu(histogram, threshold);
    }
    return threshold;
  }

  // Otsu's threshold over histogram bins 0..last (inclusive).
  static int _otsu(List<int> histogram, int last) {
    var count = 0;
    var sum = 0.0;
    for (var v = 0; v <= last; v++) {
      count += histogram[v];
      sum += v * histogram[v];
    }
    var best = 0;
    var bestVariance = -1.0;
    var backgroundCount = 0;
    var backgroundSum = 0.0;
    for (var t = 0; t < last; t++) {
      backgroundCount += histogram[t];
      if (backgroundCount == 0) continue;
      final foregroundCount = count - backgroundCount;
      if (foregroundCount == 0) break;
      backgroundSum += t * histogram[t];
      final meanBackground = backgroundSum / backgroundCount;
      final meanForeground = (sum - backgroundSum) / foregroundCount;
      final variance =
          backgroundCount * foregroundCount * math.pow(meanBackground - meanForeground, 2);
      if (variance > bestVariance) {
        bestVariance = variance.toDouble();
        best = t;
      }
    }
    return best;
  }

  static double estimateGlyphHeight(cv.Mat gray) {
    final g = gray.channels == 1 ? gray : toGrayMat(gray);
    final (_, inverted) = cv.threshold(g, 0, 255, cv.THRESH_BINARY_INV | cv.THRESH_OTSU);
    final labels = cv.Mat.empty();
    final stats = cv.Mat.empty();
    final centroids = cv.Mat.empty();
    final count = cv.connectedComponentsWithStats(
      inverted,
      labels,
      stats,
      centroids,
      8,
      cv.MatType.CV_32S,
      cv.CCL_DEFAULT,
    );
    final heights = <int>[];
    for (var i = 1; i < count; i++) {
      final h = stats.at<int>(i, cv.CC_STAT_HEIGHT);
      final area = stats.at<int>(i, cv.CC_STAT_AREA);
      if (h >= 4 && h <= gray.rows ~/ 4 && area >= 8) heights.add(h);
    }
    if (!identical(g, gray)) g.dispose();
    for (final m in [inverted, labels, stats, centroids]) {
      m.dispose();
    }
    if (heights.length < 5) return 0;
    heights.sort();
    return heights[heights.length ~/ 2].toDouble();
  }

  static cv.Mat _rotate(cv.Mat src, double angle) {
    final center = cv.Point2f(src.cols / 2, src.rows / 2);
    final m = cv.getRotationMatrix2D(center, angle, 1);
    final rotated = cv.warpAffine(
      src,
      m,
      (src.cols, src.rows),
      flags: cv.INTER_CUBIC,
      borderMode: cv.BORDER_REPLICATE,
    );
    m.dispose();
    return rotated;
  }

  static cv.Mat _replace(cv.Mat old, cv.Mat next) {
    old.dispose();
    return next;
  }

  static int _oddBlockSize(int width) {
    final size = (width / 40).round().clamp(15, 75);
    return size.isOdd ? size : size + 1;
  }
}
