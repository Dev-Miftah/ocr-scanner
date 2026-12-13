import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/utils/ids.dart';
import 'package:ocr_scanner/features/scanner/data/page_source_store.dart';
import 'package:ocr_scanner/features/scanner/data/pdf_rasterizer.dart';
import 'package:ocr_scanner/features/scanner/data/platform_image_decoder.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'page_importer.g.dart';

typedef _Normalized = ({Uint8List jpeg, int width, int height, Quad? quad});

// Turns camera shots, image files and PDFs into page sources: decoded once, EXIF applied,
// capped in size and re-encoded as JPEG, with document edges detected where it makes sense.
class PageImporter {
  const new({required this.store, this.pdf = const PdfRasterizer()});

  final PageSourceStore store;
  final PdfRasterizer pdf;

  static const maxDimension = 4000;

  Stream<ScanPage> importFile(String path, {required ImageFilter filter}) async* {
    final bytes = await File(path).readAsBytes();
    if (_isPdf(bytes)) {
      // PDF pages are already flat and clean: no edge detection, no filter.
      await for (final page in pdf.pages(path)) {
        yield await _store(await _normalizeRendered(page), ImageFilter.original);
      }
      return;
    }
    yield await _store(await _normalizeEncoded(bytes), filter);
  }

  // The live outline is only a hint: the full-resolution photo is analysed again.
  Future<ScanPage> importCapture(String path, {required ImageFilter filter, Quad? hint}) async {
    final file = File(path);
    final normalized = await _normalizeEncoded(await file.readAsBytes());
    final page = await _store((
      jpeg: normalized.jpeg,
      width: normalized.width,
      height: normalized.height,
      quad: normalized.quad ?? hint,
    ), filter);
    await file.delete();
    return page;
  }

  Future<ScanPage> _store(_Normalized normalized, ImageFilter filter) async {
    final id = newId();
    return ScanPage(
      id: id,
      sourcePath: await store.write(id, normalized.jpeg),
      sourceWidth: normalized.width,
      sourceHeight: normalized.height,
      quad: normalized.quad ?? Quad.full,
      filter: filter,
    );
  }

  static Future<_Normalized> _normalizeRendered(OcrImage page) {
    final transferable = page.toTransferable();
    return Isolate.run(() => _normalize(transferable.materialize(), detectEdges: false));
  }

  static Future<_Normalized> _normalizeEncoded(Uint8List bytes) async {
    try {
      return await Isolate.run(() => _normalize(ImageCodec.decode(bytes), detectEdges: true));
    } on UnsupportedImageException {
      final rgba = await decodeWithPlatform(bytes);
      final pixels = TransferableTypedData.fromList([rgba.pixels]);
      final (width, height) = (rgba.width, rgba.height);
      return await Isolate.run(
        () => _normalize(
          ImageCodec.fromRgba(pixels.materialize().asUint8List(), width: width, height: height),
          detectEdges: true,
        ),
      );
    }
  }

  static _Normalized _normalize(OcrImage decoded, {required bool detectEdges}) {
    final image = ImageCodec.resizeToFit(decoded, maxDimension);
    return (
      jpeg: ImageCodec.encodeJpeg(image, quality: 92),
      width: image.width,
      height: image.height,
      quad: detectEdges ? DocumentDetector.detect(image) : null,
    );
  }

  static bool _isPdf(Uint8List bytes) =>
      bytes.length > 4 &&
      bytes[0] == 0x25 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x44 &&
      bytes[3] == 0x46;
}

@Riverpod(keepAlive: true)
PageImporter pageImporter(Ref ref) => PageImporter(store: ref.watch(pageSourceStoreProvider));
