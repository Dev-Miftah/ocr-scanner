import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:ocr_kit/src/models/ocr_image.dart';

cv.Mat matFromImage(OcrImage image) {
  final type = switch (image.channels) {
    1 => cv.MatType.CV_8UC1,
    3 => cv.MatType.CV_8UC3,
    _ => cv.MatType.CV_8UC4,
  };
  return cv.Mat.fromList(image.height, image.width, type, image.pixels);
}

// Copies out of native memory, so the Mat can be disposed afterwards.
OcrImage imageFromMat(cv.Mat mat) {
  final continuous = mat.isContinuous ? mat : mat.clone();
  final image = OcrImage(
    pixels: Uint8List.fromList(continuous.data),
    width: continuous.cols,
    height: continuous.rows,
    channels: continuous.channels,
  );
  if (!identical(continuous, mat)) continuous.dispose();
  return image;
}

cv.Mat toGrayMat(cv.Mat src) => switch (src.channels) {
  1 => src.clone(),
  3 => cv.cvtColor(src, cv.COLOR_BGR2GRAY),
  _ => cv.cvtColor(src, cv.COLOR_BGRA2GRAY),
};

cv.Mat toBgrMat(cv.Mat src) => switch (src.channels) {
  1 => cv.cvtColor(src, cv.COLOR_GRAY2BGR),
  3 => src.clone(),
  _ => cv.cvtColor(src, cv.COLOR_BGRA2BGR),
};
