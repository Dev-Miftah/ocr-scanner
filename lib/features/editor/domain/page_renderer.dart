import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';

// The non-destructive edit pipeline: perspective crop, then rotation, then filter.
// Synchronous OpenCV work; run it off the UI isolate.
abstract final class PageRenderer {
  static OcrImage render(OcrImage source, ScanPage page) {
    var image = page.quad.isFull ? source : DocumentDetector.warp(source, page.quad);
    image = ImageCodec.rotateQuarterTurns(image, page.quarterTurns);
    return ImageFilters.apply(image, page.filter);
  }
}
