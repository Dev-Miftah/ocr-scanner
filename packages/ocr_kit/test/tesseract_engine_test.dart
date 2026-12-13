import 'dart:io';

import 'package:ocr_kit/ocr_kit.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late TesseractOcrEngine engine;

  setUpAll(() => engine = TesseractOcrEngine(tessdataPath: tessdataPath));
  tearDownAll(() => engine.dispose());

  test('recognises English text with word boxes on the worker isolate', () async {
    final progress = <int>[];
    final result = await engine.recognize(
      loadFixture('eng.png'),
      const OcrRequest(models: ['eng']),
      onProgress: progress.add,
    );

    final rates = ErrorRates.compute(fixtureText('eng.txt'), result.text);
    expect(rates.cer, lessThan(0.02));
    expect(result.words, isNotEmpty);
    expect(result.lines, hasLength(3));
    expect(result.words.first.text, 'The');
    expect(result.meanConfidence, greaterThan(80));
    expect(progress.last, 100);
  });

  test('reuses the loaded model for consecutive pages', () async {
    final first = await engine.recognize(loadFixture('eng.png'), const OcrRequest(models: ['eng']));
    final second = await engine.recognize(
      loadFixture('eng.png'),
      const OcrRequest(models: ['eng']),
    );
    expect(second.text, first.text);
  });

  test('reports missing models', () async {
    await expectLater(
      engine.recognize(loadFixture('eng.png'), const OcrRequest(models: ['zzz'])),
      throwsA(isA<OcrModelMissingException>().having((e) => e.models, 'models', ['zzz'])),
    );
  });

  test('honours a cancelled token', () async {
    final token = OcrCancelToken()..cancel();
    await expectLater(
      engine.recognize(
        loadFixture('eng.png'),
        const OcrRequest(models: ['eng']),
        cancelToken: token,
      ),
      throwsA(isA<OcrCancelledException>()),
    );
  });

  test('detects orientation and script', () async {
    final upright = loadFixture('eng.png', grayscale: true);
    final rotated = ImageCodec.rotateQuarterTurns(upright, 1);
    final osd = await engine.detectOrientationScript(rotated);
    expect(osd, isNotNull);
    expect(osd!.script, 'Latin');
    expect(osd.rotationDegrees, 270);

    final fixed = ImageCodec.rotateQuarterTurns(rotated, osd.rotationDegrees ~/ 90);
    final result = await engine.recognize(fixed, const OcrRequest(models: ['eng']));
    expect(result.text, contains('quick brown fox'));
  });

  test('loads models from quality subfolders alongside bundled ones', () async {
    final root = Directory.systemTemp.createTempSync('tessdata');
    addTearDown(() => root.deleteSync(recursive: true));
    File(p.join(tessdataPath, 'eng.traineddata')).copySync(p.join(root.path, 'eng.traineddata'));
    Directory(p.join(root.path, 'best')).createSync();
    File(p.join(tessdataPath, 'eng.traineddata'))
        .copySync(p.join(root.path, 'best', 'eng.traineddata'));

    final mixed = TesseractOcrEngine(tessdataPath: root.path);
    addTearDown(mixed.dispose);
    final result = await mixed.recognize(
      loadFixture('eng.png'),
      const OcrRequest(models: ['best/eng', 'eng']),
    );
    expect(result.text, contains('quick brown fox'));
  });

  // Tesseract treats letters inside a closed outline as part of that shape and skips them.
  test('reads a word enclosed by a ring once frames are removed', () async {
    final scene = loadFixture('scene.png');
    Future<String> read(PreprocessOptions options) async {
      final prepared = Preprocessor.run(scene, options);
      return (await engine.recognize(prepared.image, const OcrRequest(models: ['eng']))).text;
    }

    expect(
      await read(PreprocessOptions.standard.copyWith(removeFrames: false)),
      isNot(contains('SCAN')),
    );
    final text = await read(PreprocessOptions.standard);
    expect(text, contains('SCAN'));
    expect(text, contains('4815162342'));
  });
}
