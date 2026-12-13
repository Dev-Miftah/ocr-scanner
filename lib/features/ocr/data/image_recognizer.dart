import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/features/ocr/data/ocr_service.dart';
import 'package:ocr_scanner/features/ocr/domain/ocr_job.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'image_recognizer.g.dart';

@immutable
class ImageRecognition {
  const new({required this.sourceBytes, required this.result, this.updatedImage, this.osd});

  final Uint8List sourceBytes;
  final OcrPageResult result;

  // JPEG of the rotated or deskewed page when recognition changed it; boxes refer to this image.
  final Uint8List? updatedImage;
  final OsdResult? osd;

  Uint8List get displayedImage => updatedImage ?? sourceBytes;
}

class ImageRecognizer {
  const new(this._service);

  static const _jpegQuality = 92;

  final OcrService _service;

  Future<ImageRecognition> recognizeFile(
    String path,
    OcrJobOptions options, {
    OcrProgressCallback? onProgress,
    OcrCancelToken? cancelToken,
  }) async {
    final bytes = await File(path).readAsBytes();
    final page = await _decode(bytes);
    final outcome = await _service.recognizePage(
      page,
      options,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
    final updated = outcome.updatedPage;
    return ImageRecognition(
      sourceBytes: bytes,
      result: outcome.result,
      updatedImage: updated == null ? null : await _encodeJpeg(updated),
      osd: outcome.osd,
    );
  }

  // Static so each isolate closure captures only its argument: a closure built inside an
  // instance method shares that scope's context and would drag `this` into the message.
  static Future<OcrImage> _decode(Uint8List bytes) => Isolate.run(() => ImageCodec.decode(bytes));

  static Future<Uint8List> _encodeJpeg(OcrImage image) =>
      Isolate.run(() => ImageCodec.encodeJpeg(image, quality: _jpegQuality));
}

@Riverpod(keepAlive: true)
ImageRecognizer imageRecognizer(Ref ref) => ImageRecognizer(ref.watch(ocrServiceProvider));
