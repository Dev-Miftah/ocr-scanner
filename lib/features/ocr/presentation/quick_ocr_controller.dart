import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/features/library/data/document_repository.dart';
import 'package:ocr_scanner/features/ocr/data/image_recognizer.dart';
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

final class QuickOcrSaved extends QuickOcrState {
  const new({required this.documentId, this.osd});
  final String documentId;
  final OsdResult? osd;
}

final class QuickOcrFailed extends QuickOcrState {
  const new(this.failure);
  final AppFailure failure;
}

// Recognises one rendered page and saves it to the library.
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
      final recognition = await ref
          .read(imageRecognizerProvider)
          .recognizeFile(
            imagePath,
            options,
            cancelToken: token,
            onProgress: (p) {
              if (ref.mounted) state = QuickOcrRunning(p);
            },
          );
      final id = await ref
          .read(documentRepositoryProvider)
          .create(imageBytes: recognition.displayedImage, result: recognition.result);
      if (ref.mounted) state = QuickOcrSaved(documentId: id, osd: recognition.osd);
    } on Object catch (e, stack) {
      reportError(e, stack, context: 'while recognising $imagePath');
      if (ref.mounted) state = QuickOcrFailed(AppFailure.from(e));
    }
  }
}
