import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:ocr_kit/src/imaging/mat_convert.dart';
import 'package:ocr_kit/src/models/ocr_image.dart';

final class UnsupportedImageException implements Exception {
  const new();

  @override
  String toString() => 'UnsupportedImageException: the image could not be decoded';
}

// Synchronous OpenCV helpers. Call them from a background isolate (e.g. Isolate.run).
abstract final class ImageCodec {
  // OpenCV applies the EXIF orientation while decoding.
  static OcrImage decode(Uint8List bytes, {bool grayscale = false}) {
    final mat = cv.imdecode(bytes, grayscale ? cv.IMREAD_GRAYSCALE : cv.IMREAD_COLOR);
    try {
      if (mat.isEmpty) throw const UnsupportedImageException();
      return imageFromMat(mat);
    } finally {
      mat.dispose();
    }
  }

  // Camera frames: take the Y plane as gray, dropping row padding and subsampling on the way.
  static OcrImage fromLuminancePlane(
    Uint8List plane, {
    required int width,
    required int height,
    required int rowStride,
    int maxDimension = 640,
  }) {
    final step = math.max(1, (math.max(width, height) / maxDimension).ceil());
    final outWidth = width ~/ step;
    final outHeight = height ~/ step;
    final out = Uint8List(outWidth * outHeight);
    var i = 0;
    for (var y = 0; y < outHeight; y++) {
      final row = y * step * rowStride;
      for (var x = 0; x < outWidth; x++) {
        out[i++] = plane[row + x * step];
      }
    }
    return OcrImage(pixels: out, width: outWidth, height: outHeight, channels: 1);
  }

  static OcrImage fromRgba(Uint8List rgba, {required int width, required int height}) {
    final bgr = Uint8List(width * height * 3);
    for (var src = 0, dst = 0; dst < bgr.length; src += 4, dst += 3) {
      bgr[dst] = rgba[src + 2];
      bgr[dst + 1] = rgba[src + 1];
      bgr[dst + 2] = rgba[src];
    }
    return OcrImage(pixels: bgr, width: width, height: height, channels: 3);
  }

  static Uint8List encodeJpeg(OcrImage image, {int quality = 90}) =>
      _encode('.jpg', image, cv.VecI32.fromList([cv.IMWRITE_JPEG_QUALITY, quality]));

  static Uint8List encodePng(OcrImage image) =>
      _encode('.png', image, cv.VecI32.fromList([cv.IMWRITE_PNG_COMPRESSION, 6]));

  static OcrImage toGray(OcrImage image) => _map(image, toGrayMat);

  static OcrImage rotateQuarterTurns(OcrImage image, int quarterTurnsClockwise) {
    final turns = quarterTurnsClockwise % 4;
    if (turns == 0) return image;
    final code = switch (turns) {
      1 => cv.ROTATE_90_CLOCKWISE,
      2 => cv.ROTATE_180,
      _ => cv.ROTATE_90_COUNTERCLOCKWISE,
    };
    return _map(image, (m) => cv.rotate(m, code));
  }

  static OcrImage resizeToFit(OcrImage image, int maxDimension) {
    final longest = math.max(image.width, image.height);
    if (longest <= maxDimension) return image;
    final scale = maxDimension / longest;
    return resize(image, (image.width * scale).round(), (image.height * scale).round());
  }

  static OcrImage resize(OcrImage image, int width, int height) {
    final shrinking = width < image.width;
    return _map(
      image,
      (m) =>
          cv.resize(m, (width, height), interpolation: shrinking ? cv.INTER_AREA : cv.INTER_CUBIC),
    );
  }

  static OcrImage crop(
    OcrImage image, {
    required int left,
    required int top,
    required int width,
    required int height,
  }) {
    final x = left.clamp(0, image.width - 1);
    final y = top.clamp(0, image.height - 1);
    final w = width.clamp(1, image.width - x);
    final h = height.clamp(1, image.height - y);
    return _map(image, (m) => m.region(cv.Rect(x, y, w, h)).clone());
  }

  static Uint8List _encode(String ext, OcrImage image, cv.VecI32 params) {
    final mat = matFromImage(image);
    try {
      final (ok, bytes) = cv.imencode(ext, mat, params: params);
      if (!ok) throw StateError('Encoding $ext failed');
      return bytes;
    } finally {
      mat.dispose();
      params.dispose();
    }
  }

  static OcrImage _map(OcrImage image, cv.Mat Function(cv.Mat) op) {
    final src = matFromImage(image);
    final dst = op(src);
    try {
      return imageFromMat(dst);
    } finally {
      src.dispose();
      dst.dispose();
    }
  }
}
