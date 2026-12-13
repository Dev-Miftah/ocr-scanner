import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/storage/app_paths.dart';
import 'package:ocr_scanner/features/editor/domain/page_renderer.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'page_render_service.g.dart';

class PageRenderService {
  const new(this.tempDirectory);

  final Directory tempDirectory;

  // Downscaling the source first keeps previews fast; the quad is resolution independent.
  Future<Uint8List> preview(ScanPage page, {required int maxDimension}) =>
      _preview(page, maxDimension);

  Future<String> renderToFile(ScanPage page) async {
    final target = p.join(tempDirectory.path, 'render_${page.id}_${page.hashCode}.png');
    if (File(target).existsSync()) return target;
    await _renderPng(page, target);
    return target;
  }

  Future<Quad?> detectEdges(ScanPage page) => _detectEdges(page);

  // Static so each isolate closure captures only its arguments, never `this`.
  static Future<Uint8List> _preview(ScanPage page, int maxDimension) => Isolate.run(() {
    final source = ImageCodec.resizeToFit(
      ImageCodec.decode(File(page.sourcePath).readAsBytesSync()),
      maxDimension,
    );
    return ImageCodec.encodeJpeg(PageRenderer.render(source, page), quality: 85);
  });

  // PNG: OCR should not see JPEG artefacts around glyphs.
  static Future<void> _renderPng(ScanPage page, String target) => Isolate.run(() {
    final source = ImageCodec.decode(File(page.sourcePath).readAsBytesSync());
    File(target).writeAsBytesSync(ImageCodec.encodePng(PageRenderer.render(source, page)));
  });

  static Future<Quad?> _detectEdges(ScanPage page) => Isolate.run(
    () => DocumentDetector.detect(ImageCodec.decode(File(page.sourcePath).readAsBytesSync())),
  );
}

@Riverpod(keepAlive: true)
PageRenderService pageRenderService(Ref ref) => PageRenderService(ref.watch(appPathsProvider).temp);

// Cached briefly after the last listener leaves so swiping back and forth stays instant.
@riverpod
Future<Uint8List> pagePreview(Ref ref, ScanPage page, int maxDimension) {
  final link = ref.keepAlive();
  Timer? timer;
  ref
    ..onCancel(() => timer = Timer(const Duration(seconds: 30), link.close))
    ..onResume(() => timer?.cancel())
    ..onDispose(() => timer?.cancel());
  return ref.read(pageRenderServiceProvider).preview(page, maxDimension: maxDimension);
}
