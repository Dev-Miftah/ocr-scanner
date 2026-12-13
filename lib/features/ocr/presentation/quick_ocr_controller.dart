import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/features/ocr/data/ocr_service.dart';
import 'package:ocr_scanner/features/ocr/presentation/ocr_job_options_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'quick_ocr_controller.g.dart';

@immutable
sealed class QuickOcrState {
  const new();
}

final class QuickOcrRunning extends QuickOcrState {
  const new([this.progress = 0]);
  final int progress;
}

final class QuickOcrDone extends QuickOcrState {
  const new({required this.imageBytes, required this.result, this.osd});
  final Uint8List imageBytes;
  final OcrPageResult result;
  final OsdResult? osd;
}

final class QuickOcrFailed extends QuickOcrState {
  const new(this.failure);
  final AppFailure failure;
}

// Recognises a single image file. The full multi-page pipeline lives in the scanner/library features.
@riverpod
class QuickOcrController extends _$QuickOcrController {
  OcrCancelToken? _token;

  @override
  QuickOcrState build(String imagePath) {
    ref.onDispose(() => _token?.cancel());
    unawaited(Future.microtask(_run));
    return const QuickOcrRunning();
  }

  Future<void> retry() async {
    state = const QuickOcrRunning();
    await _run();
  }

  void cancel() => _token?.cancel();

  Future<void> _run() async {
    final token = _token = OcrCancelToken();
    try {
      final options = await ref.read(defaultOcrJobOptionsProvider.future);
      final bytes = await File(imagePath).readAsBytes();
      final page = await _decode(bytes);
      final outcome = await ref
          .read(ocrServiceProvider)
          .recognizePage(
            page,
            options,
            cancelToken: token,
            onProgress: (p) {
              if (ref.mounted) state = QuickOcrRunning(p);
            },
          );
      final updated = outcome.updatedPage;
      final display = updated == null ? bytes : await _encodeJpeg(updated);
      if (ref.mounted) {
        state = QuickOcrDone(imageBytes: display, result: outcome.result, osd: outcome.osd);
      }
    } on Object catch (e, stack) {
      reportError(e, stack, context: 'while recognising $imagePath');
      if (ref.mounted) state = QuickOcrFailed(AppFailure.from(e));
    }
  }
}

// Isolate closures must be created outside instance methods: a closure shares its scope's
// context, and any sibling closure touching `ref`/`state` would drag the notifier along.
Future<OcrImage> _decode(Uint8List bytes) => Isolate.run(() => ImageCodec.decode(bytes));

Future<Uint8List> _encodeJpeg(OcrImage image) => Isolate.run(() => ImageCodec.encodeJpeg(image));
