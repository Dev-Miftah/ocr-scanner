import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:tesseract_ffi/tesseract_ffi.dart';
import 'package:test/test.dart';

final String _tessdata = Directory('../../assets/tessdata').absolute.path;

img.Image _load(String name) => img.decodePng(File('test/fixtures/$name').readAsBytesSync())!;

void _setGrayImage(Tesseract tesseract, img.Image image) {
  final gray = image.convert(numChannels: 1);
  tesseract.setImage(
    pixels: gray.getBytes(),
    width: gray.width,
    height: gray.height,
    bytesPerPixel: 1,
  );
}

void main() {
  test('reports a Tesseract 5 version', () {
    expect(Tesseract.version, startsWith('5.'));
  });

  test('throws when a language model is missing', () {
    expect(
      () => Tesseract.init(dataPath: _tessdata, languages: 'xyz'),
      throwsA(isA<TesseractException>()),
    );
  });

  group('English recognition', () {
    late Tesseract tesseract;

    setUp(() => tesseract = Tesseract.init(dataPath: _tessdata, languages: 'eng'));
    tearDown(() => tesseract.dispose());

    test('recognises the sample text', () {
      _setGrayImage(tesseract, _load('eng.png'));
      tesseract.setSourceResolution(300);
      final control = RecognitionControl();
      addTearDown(control.dispose);

      expect(tesseract.recognize(control: control), isTrue);
      expect(control.progress, 100);

      final text = tesseract.text;
      expect(text, contains('quick brown fox'));
      expect(text, contains('OCR Scanner works fully offline.'));
      expect(text, contains('4,250.75'));
      expect(tesseract.meanConfidence, greaterThan(80));
    });

    test('produces TSV with word boxes', () {
      _setGrayImage(tesseract, _load('eng.png'));
      tesseract.recognize();
      final words = tesseract.tsv
          .split('\n')
          .map((l) => l.split('\t'))
          .where((c) => c.length == 12 && c[0] == '5')
          .toList();
      expect(words.map((c) => c[11]), contains('quick'));
    });

    test('a pre-cancelled run stops early', () {
      _setGrayImage(tesseract, _load('eng.png'));
      final control = RecognitionControl()..cancel();
      addTearDown(control.dispose);
      expect(tesseract.recognize(control: control), isFalse);
    });
  });

  test('OSD detects a rotated Latin page', () {
    final osd = Tesseract.init(
      dataPath: _tessdata,
      languages: 'osd',
      engineMode: OcrEngineMode.legacyOnly,
    );
    addTearDown(osd.dispose);
    osd.setPageSegMode(PageSegMode.osdOnly);
    _setGrayImage(osd, _load('eng_rot90.png'));
    osd.setSourceResolution(300);

    final info = osd.detectOrientationScript();
    expect(info, isNotNull);
    expect(info!.orientationDegrees, anyOf(90, 270));
    expect(info.script, 'Latin');
  });
}
