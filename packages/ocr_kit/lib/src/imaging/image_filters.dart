import 'package:dartcv4/dartcv.dart' as cv;
import 'package:ocr_kit/src/imaging/mat_convert.dart';
import 'package:ocr_kit/src/models/ocr_image.dart';

enum ImageFilter { original, grayscale, blackWhite, enhanced }

abstract final class ImageFilters {
  static OcrImage apply(OcrImage image, ImageFilter filter) {
    if (filter == ImageFilter.original) return image;
    final src = matFromImage(image);
    final dst = switch (filter) {
      ImageFilter.original => src.clone(),
      ImageFilter.grayscale => toGrayMat(src),
      ImageFilter.blackWhite => _blackWhite(src),
      ImageFilter.enhanced => _enhanced(src),
    };
    try {
      return imageFromMat(dst);
    } finally {
      src.dispose();
      dst.dispose();
    }
  }

  // Adaptive threshold copes with shadows and uneven lighting from phone photos.
  static cv.Mat _blackWhite(cv.Mat src) {
    final gray = toGrayMat(src);
    final blurred = cv.gaussianBlur(gray, (3, 3), 0);
    final blockSize = _oddBlockSize(src.cols);
    final result = cv.adaptiveThreshold(
      blurred,
      255,
      cv.ADAPTIVE_THRESH_GAUSSIAN_C,
      cv.THRESH_BINARY,
      blockSize,
      12,
    );
    gray.dispose();
    blurred.dispose();
    return result;
  }

  // CLAHE on the lightness channel lifts faded scans without shifting colours, then a mild unsharp mask.
  static cv.Mat _enhanced(cv.Mat src) {
    final bgr = toBgrMat(src);
    final lab = cv.cvtColor(bgr, cv.COLOR_BGR2Lab);
    final channels = cv.split(lab);
    final clahe = cv.createCLAHE(clipLimit: 2.5);
    final l = clahe.apply(channels[0]);
    final merged = cv.merge(cv.VecMat.fromList([l, channels[1], channels[2]]));
    final contrasted = cv.cvtColor(merged, cv.COLOR_Lab2BGR);
    final blurred = cv.gaussianBlur(contrasted, (0, 0), 3);
    final sharpened = cv.addWeighted(contrasted, 1.5, blurred, -0.5, 0);
    for (final m in [bgr, lab, l, merged, contrasted, blurred]) {
      m.dispose();
    }
    channels.dispose();
    clahe.dispose();
    return sharpened;
  }

  static int _oddBlockSize(int width) {
    final size = (width / 40).round().clamp(15, 75);
    return size.isOdd ? size : size + 1;
  }
}
