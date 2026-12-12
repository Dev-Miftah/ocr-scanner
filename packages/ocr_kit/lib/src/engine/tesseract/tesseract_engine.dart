import 'dart:async';
import 'dart:isolate';

import 'package:ocr_kit/src/engine/ocr_engine.dart';
import 'package:ocr_kit/src/engine/tesseract/tesseract_worker.dart';
import 'package:ocr_kit/src/models/ocr_image.dart';
import 'package:ocr_kit/src/models/ocr_options.dart';
import 'package:ocr_kit/src/models/ocr_result.dart';
import 'package:tesseract_ffi/tesseract_ffi.dart';

// Runs Tesseract on one long-lived worker isolate so loaded models survive between pages.
final class TesseractOcrEngine implements OcrEngine {
  new({required this.tessdataPath});

  final String tessdataPath;

  static const _progressInterval = Duration(milliseconds: 150);

  Future<SendPort>? _worker;
  Isolate? _isolate;
  ReceivePort? _inbox;
  final _pending = <int, Completer<Object?>>{};
  var _nextId = 0;
  bool _disposed = false;

  @override
  String get id => 'tesseract';

  static String get version => Tesseract.version;

  @override
  Future<OcrPageResult> recognize(
    OcrImage image,
    OcrRequest request, {
    OcrProgressCallback? onProgress,
    OcrCancelToken? cancelToken,
  }) async {
    if (cancelToken?.isCancelled ?? false) throw const OcrCancelledException();
    final control = RecognitionControl();
    void cancel() => control.cancel();
    cancelToken?.addListener(cancel);
    final timer = onProgress == null
        ? null
        : Timer.periodic(_progressInterval, (_) => onProgress(control.progress));
    try {
      final result = await _send(
        (id) => RecognizeRequest(id, image.toTransferable(), request, control.address),
      );
      onProgress?.call(100);
      return result! as OcrPageResult;
    } finally {
      timer?.cancel();
      cancelToken?.removeListener(cancel);
      control.dispose();
    }
  }

  @override
  Future<OsdResult?> detectOrientationScript(OcrImage image) async =>
      await _send((id) => OsdRequest(id, image.toTransferable())) as OsdResult?;

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    if (_worker != null) {
      (await _worker!).send(#shutdown);
    }
    _inbox?.close();
    _isolate?.kill();
    for (final pending in _pending.values) {
      pending.completeError(const OcrFailedException('Engine disposed'));
    }
    _pending.clear();
  }

  Future<Object?> _send(WorkerRequest Function(int id) build) async {
    if (_disposed) throw StateError('TesseractOcrEngine was disposed');
    final port = await (_worker ??= _spawn());
    final id = _nextId++;
    final completer = Completer<Object?>();
    _pending[id] = completer;
    port.send(build(id));
    return await completer.future;
  }

  Future<SendPort> _spawn() async {
    final inbox = _inbox = ReceivePort('tesseract-ocr');
    final ready = Completer<SendPort>();
    inbox.listen((message) {
      switch (message) {
        case SendPort():
          ready.complete(message);
        case WorkerResponse(:final id, :final value, :final error):
          final completer = _pending.remove(id);
          if (completer == null) return;
          if (error == null) {
            completer.complete(value);
          } else {
            completer.completeError(_toException(error));
          }
      }
    });
    _isolate = await Isolate.spawn(TesseractWorker.entryPoint, (
      inbox.sendPort,
      tessdataPath,
    ), debugName: 'tesseract-ocr');
    return await ready.future;
  }

  static OcrException _toException(WorkerError error) => switch (error.kind) {
    WorkerErrorKind.modelMissing => OcrModelMissingException(error.models),
    WorkerErrorKind.cancelled => const OcrCancelledException(),
    WorkerErrorKind.failed => OcrFailedException(error.message),
  };
}
