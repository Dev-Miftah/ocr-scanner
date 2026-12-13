import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/features/library/data/document_repository.dart';
import 'package:ocr_scanner/features/library/domain/document.dart';
import 'package:ocr_scanner/features/ocr/data/image_recognizer.dart';
import 'package:ocr_scanner/features/ocr/presentation/ocr_job_options_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_controller.g.dart';

@immutable
class DocumentViewState {
  const new({required this.document, this.osd, this.progress});

  final RecognisedDocument document;
  final OsdResult? osd;

  // Non-null while the page is being recognised again.
  final int? progress;

  bool get isRecognizing => progress != null;
  RecognisedPage get page => document.firstPage;

  DocumentViewState copyWith({
    RecognisedDocument? document,
    OsdResult? Function()? osd,
    int? Function()? progress,
  }) => DocumentViewState(
    document: document ?? this.document,
    osd: osd != null ? osd() : this.osd,
    progress: progress != null ? progress() : this.progress,
  );
}

@riverpod
class DocumentController extends _$DocumentController {
  static const _saveDelay = Duration(milliseconds: 600);

  late DocumentRepository _repository;
  Timer? _saveTimer;
  ({String pageId, String text})? _pendingText;
  OcrCancelToken? _token;

  @override
  Future<DocumentViewState> build(String documentId) async {
    // Captured up front: ref can't be used in onDispose, where the last edit is flushed.
    _repository = ref.watch(documentRepositoryProvider);
    ref.onDispose(() {
      _token?.cancel();
      unawaited(_flushText());
    });
    final document = await _repository.find(documentId);
    if (document == null) throw const DocumentNotFoundFailure();
    return DocumentViewState(document: document);
  }

  // Updates at once for the UI; writes are debounced so typing doesn't hit the database per key.
  void updateText(String text) {
    final current = state.value;
    if (current == null) return;
    final page = current.page;
    _pendingText = (pageId: page.id, text: text);
    state = AsyncData(
      current.copyWith(document: _withPage(current.document, page.copyWith(text: text))),
    );
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, () => unawaited(_flushText()));
  }

  Future<void> rename(String title) async {
    final current = state.requireValue;
    await _repository.rename(documentId, title);
    if (ref.mounted) {
      state = AsyncData(current.copyWith(document: current.document.copyWith(title: title.trim())));
    }
  }

  Future<void> recognizeAgain() async {
    final current = state.requireValue;
    if (current.isRecognizing) return;
    await _flushText();
    final token = _token = OcrCancelToken();
    state = AsyncData(current.copyWith(progress: () => 0));
    try {
      final options = await ref.read(defaultOcrJobOptionsProvider.future);
      final recognition = await ref
          .read(imageRecognizerProvider)
          .recognizeFile(
            current.page.imagePath,
            options,
            cancelToken: token,
            onProgress: (p) {
              if (ref.mounted) state = AsyncData(state.requireValue.copyWith(progress: () => p));
            },
          );
      final page = await _repository.replaceResult(
        documentId,
        current.page,
        result: recognition.result,
        imageBytes: recognition.updatedImage,
      );
      if (!ref.mounted) return;
      final latest = state.requireValue;
      state = AsyncData(
        latest.copyWith(
          document: _withPage(latest.document, page),
          osd: () => recognition.osd,
          progress: () => null,
        ),
      );
    } on Object catch (e, stack) {
      reportError(e, stack, context: 'while recognising document $documentId again');
      if (ref.mounted) state = AsyncData(state.requireValue.copyWith(progress: () => null));
      rethrow;
    }
  }

  void cancelRecognition() => _token?.cancel();

  Future<void> saveNow() => _flushText();

  Future<void> _flushText() async {
    _saveTimer?.cancel();
    final pending = _pendingText;
    if (pending == null) return;
    _pendingText = null;
    try {
      await _repository.updateText(documentId, pending.pageId, pending.text);
    } on Object catch (e, stack) {
      reportError(e, stack, context: 'while saving text of document $documentId');
    }
  }

  static RecognisedDocument _withPage(RecognisedDocument document, RecognisedPage page) =>
      document.copyWith(
        pages: [
          for (final p in document.pages)
            if (p.id == page.id) page else p,
        ],
      );
}
