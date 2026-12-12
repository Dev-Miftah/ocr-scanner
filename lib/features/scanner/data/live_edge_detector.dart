import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ocr_kit/ocr_kit.dart';

typedef LuminanceFrame = ({Uint8List plane, int width, int height, int rowStride});

// Finds the document outline in camera frames on a long-lived isolate. Frames that arrive
// while one is being analysed are dropped, so the preview never queues up behind detection.
class LiveEdgeDetector {
  Isolate? _isolate;
  late SendPort _worker;
  ReceivePort? _replies;
  Completer<Quad?>? _inFlight;
  Future<void>? _starting;
  bool _disposed = false;

  bool get isBusy => _inFlight != null;

  // Returns null when no document is visible; throws [StateError] if called while busy.
  Future<Quad?> detect(LuminanceFrame frame) async {
    if (_inFlight != null) throw StateError('A frame is already being analysed');
    final completer = _inFlight = Completer<Quad?>();
    // Copy before the first await: the camera may recycle the frame buffer.
    final plane = TransferableTypedData.fromList([frame.plane]);
    try {
      await (_starting ??= _start());
      if (_disposed) return null;
      _worker.send((plane, frame.width, frame.height, frame.rowStride));
      return await completer.future;
    } finally {
      _inFlight = null;
    }
  }

  Future<void> _start() async {
    final replies = _replies = ReceivePort();
    final ready = Completer<SendPort>();
    replies.listen((message) {
      if (message is SendPort) {
        ready.complete(message);
      } else {
        _inFlight?.complete(message as Quad?);
      }
    });
    _isolate = await Isolate.spawn(_entryPoint, replies.sendPort, debugName: 'live-edges');
    _worker = await ready.future;
  }

  void dispose() {
    _disposed = true;
    _inFlight?.complete(null);
    _isolate?.kill(priority: Isolate.immediate);
    _replies?.close();
  }

  static void _entryPoint(SendPort replies) {
    final inbox = ReceivePort();
    replies.send(inbox.sendPort);
    inbox.listen((message) {
      final (data, width, height, rowStride) = message as (TransferableTypedData, int, int, int);
      Quad? quad;
      try {
        final image = ImageCodec.fromLuminancePlane(
          data.materialize().asUint8List(),
          width: width,
          height: height,
          rowStride: rowStride,
        );
        quad = DocumentDetector.detect(image);
      } on Object {
        quad = null;
      }
      replies.send(quad);
    });
  }
}
