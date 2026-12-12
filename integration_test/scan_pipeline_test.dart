import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/bootstrap.dart';
import 'package:ocr_scanner/features/editor/data/page_render_service.dart';
import 'package:ocr_scanner/features/ocr/data/ocr_service.dart';
import 'package:ocr_scanner/features/ocr/domain/ocr_job.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';
import 'package:path/path.dart' as p;

import 'fixtures.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<String> writeTemp(String name, String base64) async {
    final file = File(p.join(Directory.systemTemp.path, name));
    await file.writeAsBytes(base64Decode(base64));
    return file.path;
  }

  testWidgets('imports a PDF, renders the page and recognises it', (tester) async {
    final container = await bootstrap();
    addTearDown(container.dispose);
    final session = container.read(scanSessionControllerProvider.notifier);
    await session.clear();

    await session.importFiles([await writeTemp('sample.pdf', engSamplePdfBase64)]);
    final state = container.read(scanSessionControllerProvider);
    expect(state.failure, isNull);
    expect(state.pages, hasLength(1));

    final rendered = await container
        .read(pageRenderServiceProvider)
        .renderToFile(state.pages.single);
    final outcome = await container
        .read(ocrServiceProvider)
        .recognizePage(ImageCodec.decode(File(rendered).readAsBytesSync()), const OcrJobOptions());
    expect(ErrorRates.compute(engSampleText, outcome.result.text).cer, lessThan(0.05));
    await session.clear();
  });

  testWidgets('editor rotation fixes a sideways photo before OCR', (tester) async {
    final container = await bootstrap();
    addTearDown(container.dispose);
    final session = container.read(scanSessionControllerProvider.notifier);
    await session.clear();

    final upright = ImageCodec.decode(base64Decode(engSamplePngBase64));
    final sideways = File(p.join(Directory.systemTemp.path, 'sideways.png'))
      ..writeAsBytesSync(ImageCodec.encodePng(ImageCodec.rotateQuarterTurns(upright, 3)));
    await session.importFiles([sideways.path]);
    final page = container.read(scanSessionControllerProvider).pages.single;
    session.rotate(page.id);

    final fixed = container.read(scanSessionControllerProvider).pages.single;
    final rendered = await container.read(pageRenderServiceProvider).renderToFile(fixed);
    final outcome = await container
        .read(ocrServiceProvider)
        .recognizePage(
          ImageCodec.decode(File(rendered).readAsBytesSync()),
          const OcrJobOptions(autoRotate: false),
        );
    expect(outcome.result.text, contains('quick brown fox'));
    await session.clear();
  });
}
