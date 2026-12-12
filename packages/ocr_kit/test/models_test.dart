import 'package:ocr_kit/ocr_kit.dart';
import 'package:test/test.dart';

void main() {
  group('TesseractTsvParser', () {
    const tsv =
        'level\tpage_num\tblock_num\tpar_num\tline_num\tword_num\tleft\ttop\twidth\theight\tconf\ttext\n'
        '1\t1\t0\t0\t0\t0\t0\t0\t800\t600\t-1\t\n'
        '4\t1\t1\t1\t1\t0\t40\t40\t300\t30\t-1\t\n'
        '5\t1\t1\t1\t1\t1\t40\t40\t60\t30\t96.5\tHello\n'
        '5\t1\t1\t1\t1\t2\t110\t40\t80\t30\t42.0\twörld\n'
        '5\t1\t1\t1\t2\t1\t40\t80\t60\t30\t91.0\tনমস্কার\n'
        '5\t1\t1\t1\t2\t2\t40\t80\t60\t30\t95.0\t \n';

    test('keeps only non-empty words with boxes and confidence', () {
      final words = TesseractTsvParser.parseWords(tsv);
      expect(words.map((w) => w.text), ['Hello', 'wörld', 'নমস্কার']);
      expect(words[1].box, const OcrBox(110, 40, 80, 30));
      expect(words[1].confidence, 42);
    });

    test('groups words into lines', () {
      final result = OcrPageResult(
        text: '',
        words: TesseractTsvParser.parseWords(tsv),
        meanConfidence: 0,
        imageWidth: 800,
        imageHeight: 600,
        models: const ['eng'],
        engine: 'test',
      );
      expect(result.lines.map((l) => l.text), ['Hello wörld', 'নমস্কার']);
      expect(result.lines.first.box, const OcrBox(40, 40, 150, 30));
    });
  });

  test('OcrPageResult JSON round trip', () {
    const result = OcrPageResult(
      text: 'Hello',
      words: [
        OcrWord(
          text: 'Hello',
          box: OcrBox(1, 2, 3, 4),
          confidence: 88.25,
          block: 1,
          paragraph: 1,
          line: 1,
        ),
      ],
      meanConfidence: 88,
      imageWidth: 10,
      imageHeight: 20,
      models: ['eng', 'best/ben'],
      engine: 'tesseract 5.5.5',
      elapsed: Duration(milliseconds: 1200),
    );
    final copy = OcrPageResult.fromJson(result.toJson());
    expect(copy.text, result.text);
    expect(copy.words.single.box, const OcrBox(1, 2, 3, 4));
    expect(copy.words.single.confidence, closeTo(88.3, 0.01));
    expect(copy.models, result.models);
    expect(copy.elapsed, result.elapsed);
  });

  group('Quad', () {
    test('orders arbitrary corners clockwise from top-left', () {
      final quad = Quad.fromPoints(const [
        NormalizedPoint(0.9, 0.9),
        NormalizedPoint(0.1, 0.1),
        NormalizedPoint(0.1, 0.8),
        NormalizedPoint(0.8, 0.1),
      ]);
      expect(quad.topLeft, const NormalizedPoint(0.1, 0.1));
      expect(quad.topRight, const NormalizedPoint(0.8, 0.1));
      expect(quad.bottomRight, const NormalizedPoint(0.9, 0.9));
      expect(quad.bottomLeft, const NormalizedPoint(0.1, 0.8));
    });

    test('measures movement and clamps edits', () {
      final moved = Quad.full.copyWithPoint(0, const NormalizedPoint(-0.2, 0.1));
      expect(moved.topLeft, const NormalizedPoint(0, 0.1));
      expect(moved.maxDistanceTo(Quad.full), closeTo(0.1, 1e-9));
      expect(Quad.fromJson(moved.toJson()), moved);
    });

    test('follows the image through quarter-turn rotations', () {
      const quad = Quad(
        NormalizedPoint(0.1, 0.2),
        NormalizedPoint(0.7, 0.2),
        NormalizedPoint(0.7, 0.9),
        NormalizedPoint(0.1, 0.9),
      );
      final once = quad.rotated(1);
      expect(once.topLeft.x, closeTo(0.1, 1e-9));
      expect(once.topLeft.y, closeTo(0.1, 1e-9));
      expect(once.bottomRight.x, closeTo(0.8, 1e-9));
      expect(once.bottomRight.y, closeTo(0.7, 1e-9));
      expect(quad.rotated(4), quad);
      expect(quad.rotated(1).rotated(3).maxDistanceTo(quad), lessThan(1e-9));
    });
  });

  group('ErrorRates', () {
    test('perfect match', () {
      final r = ErrorRates.compute('Hello  world\n', 'Hello world');
      expect(r.cer, 0);
      expect(r.wer, 0);
    });

    test('counts substitutions, insertions and deletions', () {
      final r = ErrorRates.compute('the quick fox', 'the quack fox jumps');
      expect(r.charErrors, 7);
      expect(r.wordErrors, 2);
      expect(r.wer, closeTo(2 / 3, 1e-9));
    });

    test('treats a Bengali conjunct as one character and normalises NFC', () {
      // "ক্ষ" is one grapheme; "য়" written decomposed must equal the precomposed form.
      expect(ErrorRates.compute('ক্ষমা', 'ক্ষমা').cer, 0);
      expect(ErrorRates.compute('য়', 'য़'.replaceAll('़', '়')).cer, 0);
      expect(ErrorRates.compute('ক্ষমা', 'কমা').charErrors, 1);
    });

    test('aggregates', () {
      final total = ErrorRates.compute('ab', 'ab') + ErrorRates.compute('cd', 'cx');
      expect(total.cer, 0.25);
    });
  });
}
