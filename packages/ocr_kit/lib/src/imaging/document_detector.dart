import 'dart:math' as math;

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:ocr_kit/src/imaging/image_codec.dart';
import 'package:ocr_kit/src/imaging/mat_convert.dart';
import 'package:ocr_kit/src/models/ocr_image.dart';
import 'package:ocr_kit/src/models/quad.dart';

abstract final class DocumentDetector {
  static const _workingSize = 480;
  static const _minAreaRatio = 0.15;

  // Finds the largest convex quadrilateral; null when nothing page-like is visible.
  static Quad? detect(OcrImage image) {
    final small = ImageCodec.resizeToFit(image, _workingSize);
    final src = matFromImage(small);
    final gray = toGrayMat(src);
    final blurred = cv.gaussianBlur(gray, (5, 5), 0);
    final edges = cv.canny(blurred, 50, 150);
    final kernel = cv.getStructuringElement(cv.MORPH_RECT, (5, 5));
    final closed = cv.morphologyEx(edges, cv.MORPH_CLOSE, kernel);
    final (contours, hierarchy) = cv.findContours(closed, cv.RETR_LIST, cv.CHAIN_APPROX_SIMPLE);

    final minArea = small.width * small.height * _minAreaRatio;
    var bestArea = 0.0;
    List<cv.Point>? best;
    for (final contour in contours) {
      final perimeter = cv.arcLength(contour, true);
      final approx = cv.approxPolyDP(contour, 0.02 * perimeter, true);
      if (approx.length == 4 && cv.isContourConvex(approx)) {
        final area = cv.contourArea(approx);
        if (area > minArea && area > bestArea) {
          bestArea = area;
          best = approx.toList();
        }
      }
      approx.dispose();
    }
    for (final m in [src, gray, blurred, edges, kernel, closed]) {
      m.dispose();
    }
    contours.dispose();
    hierarchy.dispose();

    if (best == null) return null;
    return Quad.fromPoints([
      for (final p in best) NormalizedPoint(p.x / small.width, p.y / small.height),
    ]);
  }

  // Perspective-corrects the quad into an upright rectangle.
  static OcrImage warp(OcrImage image, Quad quad) {
    if (quad.isFull) return image;
    final pts = [for (final p in quad.points) (p.x * image.width, p.y * image.height)];
    double dist((double, double) a, (double, double) b) =>
        math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));
    final width = math.max(dist(pts[0], pts[1]), dist(pts[3], pts[2])).round().clamp(1, 20000);
    final height = math.max(dist(pts[0], pts[3]), dist(pts[1], pts[2])).round().clamp(1, 20000);

    final from = cv.VecPoint.fromList([for (final p in pts) cv.Point(p.$1.round(), p.$2.round())]);
    final to = cv.VecPoint.fromList([
      cv.Point(0, 0),
      cv.Point(width - 1, 0),
      cv.Point(width - 1, height - 1),
      cv.Point(0, height - 1),
    ]);
    final transform = cv.getPerspectiveTransform(from, to);
    final src = matFromImage(image);
    final dst = cv.warpPerspective(src, transform, (width, height), flags: cv.INTER_CUBIC);
    try {
      return imageFromMat(dst);
    } finally {
      for (final m in [transform, src, dst]) {
        m.dispose();
      }
      from.dispose();
      to.dispose();
    }
  }
}
