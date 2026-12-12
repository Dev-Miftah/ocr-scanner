import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/storage/app_paths.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ocr_engine_provider.g.dart';

@Riverpod(keepAlive: true)
OcrEngine ocrEngine(Ref ref) {
  final engine = TesseractOcrEngine(tessdataPath: ref.watch(appPathsProvider).tessdata.path);
  ref.onDispose(engine.dispose);
  return engine;
}
