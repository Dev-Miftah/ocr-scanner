import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/bootstrap.dart';
import 'package:ocr_scanner/features/ocr/data/ocr_service.dart';
import 'package:ocr_scanner/features/ocr/domain/ocr_job.dart';

import 'fixtures.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('recognises the English sample with the bundled model', (tester) async {
    final container = await bootstrap();
    addTearDown(container.dispose);

    final page = ImageCodec.decode(base64Decode(engSamplePngBase64));
    final outcome = await container
        .read(ocrServiceProvider)
        .recognizePage(page, const OcrJobOptions());

    final rates = ErrorRates.compute(engSampleText, outcome.result.text);
    expect(rates.cer, lessThan(0.03), reason: outcome.result.text);
    expect(outcome.result.words, isNotEmpty);
    expect(outcome.result.meanConfidence, greaterThan(75));
  });

  testWidgets('auto-rotates a sideways page', (tester) async {
    final container = await bootstrap();
    addTearDown(container.dispose);

    final upright = ImageCodec.decode(base64Decode(engSamplePngBase64));
    final sideways = ImageCodec.rotateQuarterTurns(upright, 1);
    final outcome = await container
        .read(ocrServiceProvider)
        .recognizePage(sideways, const OcrJobOptions());

    expect(outcome.updatedPage, isNotNull);
    expect(outcome.result.text, contains('quick brown fox'));
  });
}
