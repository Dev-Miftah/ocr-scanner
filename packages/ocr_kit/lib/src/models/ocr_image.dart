import 'dart:isolate';
import 'dart:typed_data';

import 'package:meta/meta.dart';

// Raw 8-bit pixels: 1 channel (gray), 3 (BGR, OpenCV order) or 4 (BGRA).
@immutable
final class OcrImage {
  const new({
    required this.pixels,
    required this.width,
    required this.height,
    required this.channels,
  }) : assert(channels == 1 || channels == 3 || channels == 4, 'Unsupported channel count');

  final Uint8List pixels;
  final int width;
  final int height;
  final int channels;

  int get bytesPerLine => width * channels;

  TransferableOcrImage toTransferable() =>
      TransferableOcrImage._(TransferableTypedData.fromList([pixels]), width, height, channels);
}

// Moves pixel buffers between isolates without copying.
final class TransferableOcrImage {
  new _(this._data, this.width, this.height, this.channels);

  final TransferableTypedData _data;
  final int width;
  final int height;
  final int channels;

  OcrImage materialize() => OcrImage(
    pixels: _data.materialize().asUint8List(),
    width: width,
    height: height,
    channels: channels,
  );
}
