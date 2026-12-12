import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/features/editor/domain/page_renderer.dart';
import 'package:ocr_scanner/features/scanner/data/page_importer.dart';
import 'package:ocr_scanner/features/scanner/data/page_source_store.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

const _document = 'packages/ocr_kit/test/fixtures/document.png';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late PageImporter importer;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('importer');
    addTearDown(() => temp.deleteSync(recursive: true));
    importer = PageImporter(store: PageSourceStore(Directory(p.join(temp.path, 'session'))));
    // path_provider has no host implementation under flutter test.
    Pdfrx.cacheDirectoryPath = temp.path;
  });

  test('normalises a photo and finds the document edges', () async {
    final pages = await importer.importFile(_document, filter: ImageFilter.enhanced).toList();
    final page = pages.single;

    expect(File(page.sourcePath).existsSync(), isTrue);
    expect(p.isWithin(temp.path, page.sourcePath), isTrue);
    expect(page.filter, ImageFilter.enhanced);
    expect(page.quad.isFull, isFalse);
    expect(math.max(page.sourceWidth, page.sourceHeight), lessThanOrEqualTo(4000));

    final source = ImageCodec.decode(File(page.sourcePath).readAsBytesSync());
    expect((source.width, source.height), (page.sourceWidth, page.sourceHeight));
    final upright = PageRenderer.render(source, page);
    final turned = PageRenderer.render(source, page.rotatedClockwise());
    expect(upright.width, lessThan(source.width), reason: 'the background is cropped away');
    expect((turned.width, turned.height), (upright.height, upright.width));
    expect(upright.channels, 3, reason: 'the enhanced filter keeps colour');
  });

  test('a capture keeps the live outline when the photo has no clear edges', () async {
    final photo = File(p.join(temp.path, 'capture.png'));
    await photo.writeAsBytes(
      ImageCodec.encodePng(
        OcrImage(pixels: Uint8List(64 * 48 * 3), width: 64, height: 48, channels: 3),
      ),
    );
    const hint = Quad(
      NormalizedPoint(0.2, 0.2),
      NormalizedPoint(0.8, 0.2),
      NormalizedPoint(0.8, 0.8),
      NormalizedPoint(0.2, 0.8),
    );
    final page = await importer.importCapture(
      photo.path,
      filter: ImageFilter.grayscale,
      hint: hint,
    );
    expect(page.quad, hint);
    expect(photo.existsSync(), isFalse, reason: 'the camera temp file is cleaned up');
  });

  test('rasterises every PDF page without edge detection or filter', () async {
    final pages = await importer
        .importFile('test/fixtures/two_pages.pdf', filter: ImageFilter.enhanced)
        .toList();
    expect(pages, hasLength(2));
    for (final page in pages) {
      expect(page.quad.isFull, isTrue);
      expect(page.filter, ImageFilter.original);
      expect(File(page.sourcePath).existsSync(), isTrue);
    }
  });

  test('rejects files that are neither images nor PDFs', () async {
    final junk = File(p.join(temp.path, 'notes.txt'))..writeAsStringSync('not an image');
    await expectLater(
      importer.importFile(junk.path, filter: ImageFilter.original).toList(),
      throwsA(isA<UnsupportedFormatFailure>()),
    );
  });
}
