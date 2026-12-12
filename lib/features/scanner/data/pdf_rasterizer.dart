import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfRasterizer {
  const new({this.dpi = 200, this.maxDimension = 3500});

  final int dpi;
  final int maxDimension;

  static Future<void>? _initialized;

  // Pages are rendered one at a time as the stream is listened to; cancelling closes the file.
  Stream<OcrImage> pages(String path) async* {
    await (_initialized ??= pdfrxFlutterInitialize());
    final PdfDocument document;
    try {
      document = await PdfDocument.openFile(path);
    } on PdfException {
      throw const UnsupportedFormatFailure();
    }
    try {
      for (final page in document.pages) {
        yield await _render(page);
      }
    } finally {
      await document.dispose();
    }
  }

  Future<OcrImage> _render(PdfPage page) async {
    // PDF units are points (1/72 inch).
    var scale = dpi / 72;
    final longest = math.max(page.width, page.height) * scale;
    if (longest > maxDimension) scale *= maxDimension / longest;
    final width = (page.width * scale).round();
    final height = (page.height * scale).round();

    final image = await page.render(
      fullWidth: width.toDouble(),
      fullHeight: height.toDouble(),
      backgroundColor: 0xFFFFFFFF,
    );
    if (image == null) throw const UnsupportedFormatFailure();
    try {
      // The pixel buffer belongs to PDFium and is freed by dispose().
      return OcrImage(
        pixels: Uint8List.fromList(image.pixels),
        width: image.width,
        height: image.height,
        channels: 4,
      );
    } finally {
      image.dispose();
    }
  }
}
