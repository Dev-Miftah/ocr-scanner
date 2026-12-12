import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_kit/src/imaging/mat_convert.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('ImageCodec', () {
    test('decodes, encodes and rotates', () {
      final image = loadFixture('eng.png');
      expect(image.channels, 3);
      final gray = ImageCodec.toGray(image);
      expect(gray.channels, 1);

      final png = ImageCodec.decode(ImageCodec.encodePng(gray), grayscale: true);
      expect((png.width, png.height), (gray.width, gray.height));

      final rotated = ImageCodec.rotateQuarterTurns(gray, 1);
      expect((rotated.width, rotated.height), (gray.height, gray.width));
    });

    test('rejects data that is not an image', () {
      expect(
        () => ImageCodec.decode(Uint8List.fromList(fixtureText('eng.txt').codeUnits)),
        throwsA(isA<UnsupportedImageException>()),
      );
    });

    test('samples a padded luminance plane', () {
      final plane = Uint8List(12 * 8);
      for (var y = 0; y < 8; y++) {
        for (var x = 0; x < 10; x++) {
          plane[y * 12 + x] = x + y * 10;
        }
      }
      final image = ImageCodec.fromLuminancePlane(
        plane,
        width: 10,
        height: 8,
        rowStride: 12,
        maxDimension: 5,
      );
      expect((image.width, image.height, image.channels), (5, 4, 1));
      expect(image.pixels.sublist(0, 5), [0, 2, 4, 6, 8]);
      expect(image.pixels[5], 20);
    });

    test('converts RGBA to BGR', () {
      final image = ImageCodec.fromRgba(
        Uint8List.fromList([1, 2, 3, 255, 4, 5, 6, 255]),
        width: 2,
        height: 1,
      );
      expect(image.channels, 3);
      expect(image.pixels, [3, 2, 1, 6, 5, 4]);
    });

    test('resizeToFit keeps the aspect ratio', () {
      final image = loadFixture('document.png');
      final small = ImageCodec.resizeToFit(image, 400);
      expect(math.max(small.width, small.height), 400);
      expect(small.width / small.height, closeTo(image.width / image.height, 0.01));
    });
  });

  group('ImageFilters', () {
    final image = loadFixture('document.png');

    test('grayscale and black & white return one channel', () {
      expect(ImageFilters.apply(image, ImageFilter.grayscale).channels, 1);
      final bw = ImageFilters.apply(image, ImageFilter.blackWhite);
      expect(bw.channels, 1);
      expect(bw.pixels.every((p) => p == 0 || p == 255), isTrue);
    });

    test('enhanced keeps colour and size', () {
      final enhanced = ImageFilters.apply(image, ImageFilter.enhanced);
      expect(enhanced.channels, 3);
      expect((enhanced.width, enhanced.height), (image.width, image.height));
    });
  });

  group('DocumentDetector', () {
    test('finds the page corners', () {
      final quad = DocumentDetector.detect(loadFixture('document.png'));
      expect(quad, isNotNull);
      const expected = [(150, 90), (640, 120), (690, 520), (110, 480)];
      for (var i = 0; i < 4; i++) {
        expect(quad!.points[i].x * 800, closeTo(expected[i].$1, 12));
        expect(quad.points[i].y * 600, closeTo(expected[i].$2, 12));
      }
    });

    test('warps the page to an upright rectangle', () {
      final image = loadFixture('document.png');
      final quad = DocumentDetector.detect(image)!;
      final warped = DocumentDetector.warp(image, quad);
      expect(warped.width, closeTo(560, 40));
      expect(warped.height, closeTo(400, 40));
    });

    test('returns null when there is no page', () {
      final blank = OcrImage(
        pixels: Uint8List(200 * 100)..fillRange(0, 200 * 100, 128),
        width: 200,
        height: 100,
        channels: 1,
      );
      expect(DocumentDetector.detect(blank), isNull);
    });
  });

  group('Preprocessor', () {
    test('estimates the skew of rotated text', () {
      final mat = matFromImage(loadFixture('eng_skew5.png', grayscale: true));
      expect(Preprocessor.estimateSkew(mat).abs(), closeTo(5, 1));
      mat.dispose();
    });

    test('deskew levels the text', () {
      final result = Preprocessor.run(
        loadFixture('eng_skew5.png'),
        const PreprocessOptions(upscaleSmallText: false),
      );
      final mat = matFromImage(result.image);
      expect(Preprocessor.estimateSkew(mat).abs(), lessThan(1));
      mat.dispose();
    });

    test('upscales small text', () {
      final result = Preprocessor.run(loadFixture('eng_small.png'), PreprocessOptions.standard);
      expect(result.scale, greaterThan(1.5));
    });

    test('binarise produces a black and white image', () {
      final result = Preprocessor.run(
        loadFixture('eng.png'),
        const PreprocessOptions(binarize: BinarizeMode.otsu, deskew: false),
      );
      expect(result.image.channels, 1);
      expect(result.image.pixels.every((p) => p == 0 || p == 255), isTrue);
    });

    test('options survive a JSON round trip', () {
      expect(
        PreprocessOptions.fromJson(PreprocessOptions.aggressive.toJson()),
        PreprocessOptions.aggressive,
      );
    });
  });
}
