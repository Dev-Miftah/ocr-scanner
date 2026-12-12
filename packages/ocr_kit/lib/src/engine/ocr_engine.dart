import 'dart:async';

import 'package:ocr_kit/src/models/ocr_image.dart';
import 'package:ocr_kit/src/models/ocr_options.dart';
import 'package:ocr_kit/src/models/ocr_result.dart';

sealed class OcrException implements Exception {
  const new(this.message);
  final String message;

  @override
  String toString() => 'OcrException: $message';
}

final class OcrModelMissingException extends OcrException {
  const new(this.models) : super('Missing or unreadable model(s)');
  final List<String> models;
}

final class OcrCancelledException extends OcrException {
  const new() : super('Recognition was cancelled');
}

final class OcrFailedException extends OcrException {
  const new(super.message);
}

final class OcrCancelToken {
  final _listeners = <void Function()>[];
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }

  void addListener(void Function() listener) {
    if (_cancelled) {
      listener();
    } else {
      _listeners.add(listener);
    }
  }

  void removeListener(void Function() listener) => _listeners.remove(listener);
}

typedef OcrProgressCallback = void Function(int percent);

// Engine-agnostic contract; UI, export and search only see these types.
abstract interface class OcrEngine {
  String get id;

  Future<OcrPageResult> recognize(
    OcrImage image,
    OcrRequest request, {
    OcrProgressCallback? onProgress,
    OcrCancelToken? cancelToken,
  });

  Future<OsdResult?> detectOrientationScript(OcrImage image);

  Future<void> dispose();
}
