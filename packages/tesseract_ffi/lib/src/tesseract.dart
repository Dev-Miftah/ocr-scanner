import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:tesseract_ffi/src/bindings.dart';
import 'package:tesseract_ffi/src/enums.dart';

class TesseractException implements Exception {
  const new(this.message);
  final String message;

  @override
  String toString() => 'TesseractException: $message';
}

final class OsdInfo {
  const new({
    required this.orientationDegrees,
    required this.orientationConfidence,
    required this.script,
    required this.scriptConfidence,
  });

  // Clockwise rotation of the page content; rotate by -orientationDegrees to upright it.
  final int orientationDegrees;
  final double orientationConfidence;
  final String script;
  final double scriptConfidence;

  @override
  String toString() =>
      'OsdInfo($orientationDegrees°, ${orientationConfidence.toStringAsFixed(2)}, '
      '$script, ${scriptConfidence.toStringAsFixed(2)})';
}

// Shared cancel/progress block. It lives in native memory so another isolate can flip the cancel
// flag by address while recognition blocks this one.
final class RecognitionControl implements Finalizable {
  factory() {
    final pointer = calloc<Int32>(controlLength);
    final control = RecognitionControl._(pointer);
    _finalizer.attach(control, pointer.cast(), detach: control);
    return control;
  }

  new _(this._pointer);

  static final _finalizer = NativeFinalizer(calloc.nativeFree);

  final Pointer<Int32> _pointer;
  bool _disposed = false;

  int get address => _pointer.address;
  int get progress => _pointer[controlProgress];
  bool get isCancelled => _pointer[controlCancel] != 0;

  void cancel() => _pointer[controlCancel] = 1;

  void reset() {
    _pointer[controlCancel] = 0;
    _pointer[controlProgress] = 0;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _finalizer.detach(this);
    calloc.free(_pointer);
  }

  static int progressAt(int address) => Pointer<Int32>.fromAddress(address)[controlProgress];
  static void cancelAt(int address) => Pointer<Int32>.fromAddress(address)[controlCancel] = 1;
  static bool isCancelledAt(int address) => Pointer<Int32>.fromAddress(address)[controlCancel] != 0;

  Pointer<Int32> get pointer => _pointer;
}

// Not thread-safe: use one instance per isolate.
final class Tesseract implements Finalizable {
  new _(this._handle, this.languages);

  factory init({
    required String dataPath,
    required String languages,
    OcrEngineMode engineMode = OcrEngineMode.automatic,
    Map<String, String> variables = const {},
  }) {
    final handle = tffiCreate();
    final result = using((arena) {
      final names = arena<Pointer<Utf8>>(variables.length);
      final values = arena<Pointer<Utf8>>(variables.length);
      var i = 0;
      for (final MapEntry(:key, :value) in variables.entries) {
        names[i] = key.toNativeUtf8(allocator: arena);
        values[i] = value.toNativeUtf8(allocator: arena);
        i++;
      }
      return tffiInit(
        handle,
        _withTrailingSeparator(dataPath).toNativeUtf8(allocator: arena),
        languages.toNativeUtf8(allocator: arena),
        engineMode.value,
        names,
        values,
        variables.length,
      );
    });
    if (result != 0) {
      tffiDestroy(handle);
      throw TesseractException('Could not load "$languages" from $dataPath');
    }
    final tesseract = Tesseract._(handle, languages);
    _finalizer.attach(tesseract, handle, detach: tesseract);
    return tesseract;
  }

  static final _finalizer = NativeFinalizer(Native.addressOf(tffiDestroy));

  static String get version => tffiVersion().toDartString();

  final Pointer<Void> _handle;
  final String languages;
  bool _disposed = false;

  void setPageSegMode(PageSegMode mode) => tffiSetPageSegMode(_live, mode.value);

  bool setVariable(String name, String value) => using(
    (arena) =>
        tffiSetVariable(
          _live,
          name.toNativeUtf8(allocator: arena),
          value.toNativeUtf8(allocator: arena),
        ) ==
        1,
  );

  // Tesseract copies the pixels, so the native buffer is released right away.
  void setImage({
    required Uint8List pixels,
    required int width,
    required int height,
    required int bytesPerPixel,
    int? bytesPerLine,
  }) {
    final stride = bytesPerLine ?? width * bytesPerPixel;
    if (pixels.length < stride * height) {
      throw ArgumentError('Pixel buffer is smaller than height * bytesPerLine');
    }
    using((arena) {
      final buffer = arena<Uint8>(pixels.length);
      buffer.asTypedList(pixels.length).setAll(0, pixels);
      tffiSetImage(_live, buffer, width, height, bytesPerPixel, stride);
    });
  }

  void setSourceResolution(int ppi) => tffiSetSourceResolution(_live, ppi);

  // Returns false when cancelled or failed.
  bool recognize({RecognitionControl? control}) =>
      tffiRecognize(_live, control?.pointer ?? nullptr) == 0;

  // For a RecognitionControl owned by another isolate, passed by address.
  bool recognizeWithControlAddress(int address) =>
      tffiRecognize(_live, Pointer<Int32>.fromAddress(address)) == 0;

  String get text => _takeText(tffiGetUtf8Text(_live));
  String get tsv => _takeText(tffiGetTsvText(_live));
  String get hocr => _takeText(tffiGetHocrText(_live));
  int get meanConfidence => tffiMeanTextConf(_live);

  // Requires an instance initialised with the "osd" model.
  OsdInfo? detectOrientationScript() => using((arena) {
    const capacity = 64;
    final deg = arena<Int32>();
    final degConf = arena<Float>();
    final script = arena<Uint8>(capacity).cast<Utf8>();
    final scriptConf = arena<Float>();
    final ok = tffiDetectOsd(_live, deg, degConf, script, capacity, scriptConf) == 1;
    if (!ok) return null;
    return OsdInfo(
      orientationDegrees: deg.value,
      orientationConfidence: degConf.value,
      script: script.toDartString(),
      scriptConfidence: scriptConf.value,
    );
  });

  void clear() => tffiClear(_live);

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _finalizer.detach(this);
    tffiDestroy(_handle);
  }

  Pointer<Void> get _live {
    if (_disposed) throw StateError('Tesseract instance was disposed');
    return _handle;
  }

  static String _takeText(Pointer<Utf8> pointer) {
    if (pointer == nullptr) return '';
    try {
      return pointer.toDartString();
    } finally {
      tffiFreeText(pointer);
    }
  }

  static String _withTrailingSeparator(String path) =>
      path.endsWith('/') || path.endsWith(r'\') ? path : '$path/';
}
