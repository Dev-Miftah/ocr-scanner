import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/features/library/data/document_repository.dart';
import 'package:ocr_scanner/features/ocr/data/ocr_service.dart';
import 'package:ocr_scanner/features/ocr/domain/ocr_job.dart';
import 'package:ocr_scanner/features/ocr/presentation/ocr_job_options_provider.dart';
import 'package:ocr_scanner/features/ocr/presentation/quick_ocr_controller.dart';

import '../../helpers/pump_app.dart';

const _image = 'packages/ocr_kit/test/fixtures/eng.png';

class _FakeOcrService extends Fake implements OcrService {
  OcrImage? received;

  @override
  Future<PageOcrOutcome> recognizePage(
    OcrImage page,
    OcrJobOptions options, {
    OcrProgressCallback? onProgress,
    OcrCancelToken? cancelToken,
  }) async {
    received = page;
    onProgress?.call(50);
    return PageOcrOutcome(
      result: OcrPageResult.empty,
      updatedPage: ImageCodec.rotateQuarterTurns(page, 1),
    );
  }
}

class _FakeDocumentRepository extends Fake implements DocumentRepository {
  Uint8List? savedImage;

  @override
  Future<String> create({required Uint8List imageBytes, required OcrPageResult result}) async {
    savedImage = imageBytes;
    return 'doc-1';
  }
}

void main() {
  // Regression: the controller used to build Isolate.run closures inside its own methods,
  // which captured the notifier and failed with "object is unsendable" on every image.
  test('decodes and re-encodes the page on background isolates, then saves it', () async {
    final service = _FakeOcrService();
    final repository = _FakeDocumentRepository();
    final container = ProviderContainer(
      overrides: [
        ...await baseOverrides(),
        ocrServiceProvider.overrideWithValue(service),
        documentRepositoryProvider.overrideWithValue(repository),
        defaultOcrJobOptionsProvider.overrideWith((ref) async => const OcrJobOptions()),
      ],
    );
    addTearDown(container.dispose);

    final done = Completer<QuickOcrState>();
    container.listen(quickOcrControllerProvider(_image), (_, next) {
      if (next is! QuickOcrRunning && !done.isCompleted) done.complete(next);
    }, fireImmediately: true);

    final state = await done.future.timeout(const Duration(seconds: 30));
    expect(state, isA<QuickOcrSaved>(), reason: state is QuickOcrFailed ? '${state.failure}' : '');
    expect((state as QuickOcrSaved).documentId, 'doc-1');
    expect(service.received?.width, greaterThan(0));

    // The rotated page is what gets saved, since the word boxes refer to it.
    final shown = ImageCodec.decode(repository.savedImage!);
    final source = ImageCodec.decode(File(_image).readAsBytesSync());
    expect((shown.width, shown.height), (source.height, source.width));
  });
}
