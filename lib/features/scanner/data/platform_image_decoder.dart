import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ocr_scanner/core/errors/app_failure.dart';

typedef RgbaImage = ({Uint8List pixels, int width, int height});

// Fallback for formats OpenCV cannot read (HEIC/HEIF). Flutter hands these to the platform
// decoder on Android 9+, iOS and macOS. Must run on the root isolate.
Future<RgbaImage> decodeWithPlatform(Uint8List bytes) async {
  final ui.Codec codec;
  try {
    codec = await ui.instantiateImageCodec(bytes);
  } on Exception {
    throw const UnsupportedFormatFailure();
  }
  try {
    final frame = await codec.getNextFrame();
    final image = frame.image;
    try {
      final data = await image.toByteData();
      if (data == null) throw const UnsupportedFormatFailure();
      return (pixels: data.buffer.asUint8List(), width: image.width, height: image.height);
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
