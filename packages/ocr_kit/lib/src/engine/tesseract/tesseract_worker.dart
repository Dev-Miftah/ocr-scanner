import 'dart:isolate';

import 'package:ocr_kit/src/engine/tesseract/tsv_parser.dart';
import 'package:ocr_kit/src/models/ocr_image.dart';
import 'package:ocr_kit/src/models/ocr_options.dart';
import 'package:ocr_kit/src/models/ocr_result.dart';
import 'package:tesseract_ffi/tesseract_ffi.dart';

// ── Messages ──

sealed class WorkerRequest {
  const new(this.id);
  final int id;
}

final class RecognizeRequest extends WorkerRequest {
  const new(super.id, this.image, this.request, this.controlAddress);
  final TransferableOcrImage image;
  final OcrRequest request;
  final int controlAddress;
}

final class OsdRequest extends WorkerRequest {
  const new(super.id, this.image);
  final TransferableOcrImage image;
}

final class WorkerResponse {
  const new(this.id, {this.value, this.error});
  final int id;
  final Object? value;
  final WorkerError? error;
}

enum WorkerErrorKind { modelMissing, cancelled, failed }

final class WorkerError {
  const new(this.kind, this.message, [this.models = const []]);
  final WorkerErrorKind kind;
  final String message;
  final List<String> models;
}

// ── Isolate side ──

final class TesseractWorker {
  new _(this._tessdataPath);

  final String _tessdataPath;
  Tesseract? _ocr;
  Tesseract? _osd;

  static void entryPoint((SendPort, String) args) {
    final (replyTo, tessdataPath) = args;
    final worker = TesseractWorker._(tessdataPath);
    final inbox = ReceivePort();
    replyTo.send(inbox.sendPort);
    inbox.listen((message) {
      if (message is WorkerRequest) {
        replyTo.send(worker._handle(message));
      } else if (message == #shutdown) {
        worker._dispose();
        inbox.close();
      }
    });
  }

  WorkerResponse _handle(WorkerRequest request) {
    try {
      return switch (request) {
        RecognizeRequest() => WorkerResponse(request.id, value: _recognize(request)),
        OsdRequest() => WorkerResponse(request.id, value: _detectOsd(request)),
      };
    } on _WorkerFailure catch (e) {
      return WorkerResponse(request.id, error: WorkerError(e.kind, e.message));
    } on TesseractException catch (e) {
      final models = request is RecognizeRequest ? request.request.models : const ['osd'];
      return WorkerResponse(
        request.id,
        error: WorkerError(WorkerErrorKind.modelMissing, e.message, models),
      );
    } on Object catch (e) {
      return WorkerResponse(request.id, error: WorkerError(WorkerErrorKind.failed, '$e'));
    }
  }

  OcrPageResult _recognize(RecognizeRequest message) {
    final stopwatch = Stopwatch()..start();
    final request = message.request;
    final options = request.options;
    final tesseract = _engineFor(request);
    final image = message.image.materialize();

    tesseract
      ..setPageSegMode(_psm(options.segmentation))
      ..setVariable('preserve_interword_spaces', options.preserveInterwordSpaces ? '1' : '0');
    for (final MapEntry(:key, :value) in options.variables.entries) {
      tesseract.setVariable(key, value);
    }
    _setImage(tesseract, image);
    tesseract.setSourceResolution(options.dpi);

    if (!tesseract.recognizeWithControlAddress(message.controlAddress)) {
      final cancelled = _isCancelled(message.controlAddress);
      tesseract.clear();
      throw _WorkerFailure(
        cancelled ? WorkerErrorKind.cancelled : WorkerErrorKind.failed,
        cancelled ? 'cancelled' : 'Recognition failed',
      );
    }

    final result = OcrPageResult(
      text: tesseract.text,
      words: TesseractTsvParser.parseWords(tesseract.tsv),
      meanConfidence: tesseract.meanConfidence.toDouble(),
      imageWidth: image.width,
      imageHeight: image.height,
      models: request.models,
      engine: 'tesseract ${Tesseract.version}',
      elapsed: stopwatch.elapsed,
    );
    tesseract.clear();
    return result;
  }

  OsdResult? _detectOsd(OsdRequest message) {
    final osd = _osd ??= Tesseract.init(
      dataPath: _tessdataPath,
      languages: 'osd',
      engineMode: OcrEngineMode.legacyOnly,
    );
    _setImage(osd..setPageSegMode(PageSegMode.osdOnly), message.image.materialize());
    osd.setSourceResolution(300);
    final info = osd.detectOrientationScript();
    osd.clear();
    if (info == null) return null;
    return OsdResult(
      // Tesseract reports how far the text is rotated clockwise; undoing it is the opposite turn.
      rotationDegrees: (360 - info.orientationDegrees) % 360,
      orientationConfidence: info.orientationConfidence,
      script: info.script,
      scriptConfidence: info.scriptConfidence,
    );
  }

  // Loading models is the slow part, so the instance is reused while the language set is unchanged.
  Tesseract _engineFor(OcrRequest request) {
    final spec = request.languageSpec;
    final current = _ocr;
    if (current != null && current.languages == spec) return current;
    current?.dispose();
    _ocr = null;
    return _ocr = Tesseract.init(
      dataPath: _tessdataPath,
      languages: spec,
      engineMode: OcrEngineMode.lstmOnly,
    );
  }

  static void _setImage(Tesseract tesseract, OcrImage image) => tesseract.setImage(
    pixels: image.pixels,
    width: image.width,
    height: image.height,
    bytesPerPixel: image.channels,
    bytesPerLine: image.bytesPerLine,
  );

  static bool _isCancelled(int address) => RecognitionControl.isCancelledAt(address);

  static PageSegMode _psm(PageSegmentation segmentation) => switch (segmentation) {
    PageSegmentation.auto => PageSegMode.auto,
    PageSegmentation.singleColumn => PageSegMode.singleColumn,
    PageSegmentation.singleBlock => PageSegMode.singleBlock,
    PageSegmentation.sparseText => PageSegMode.sparseText,
    PageSegmentation.singleLine => PageSegMode.singleLine,
  };

  void _dispose() {
    _ocr?.dispose();
    _osd?.dispose();
  }
}

final class _WorkerFailure implements Exception {
  const new(this.kind, this.message);
  final WorkerErrorKind kind;
  final String message;
}
