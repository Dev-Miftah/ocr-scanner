import 'dart:isolate';

import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/features/ocr/data/bundled_models_installer.dart';
import 'package:ocr_scanner/features/ocr/data/ocr_engine_provider.dart';
import 'package:ocr_scanner/features/ocr/domain/ocr_job.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ocr_service.g.dart';

class OcrService {
  const new(this._engine, this._modelsReady);

  final OcrEngine _engine;
  final Future<void> Function() _modelsReady;

  Future<PageOcrOutcome> recognizePage(
    OcrImage page,
    OcrJobOptions options, {
    OcrProgressCallback? onProgress,
    OcrCancelToken? cancelToken,
  }) async {
    await _modelsReady();
    final stopwatch = Stopwatch()..start();

    var image = page;
    var changed = false;
    OsdResult? osd;
    if (options.autoRotate) {
      final probe = await Isolate.run(() => ImageCodec.toGray(ImageCodec.resizeToFit(page, 2000)));
      osd = await _safeOsd(probe);
      if (osd != null && osd.isOrientationReliable && osd.rotationDegrees != 0) {
        final turns = osd.rotationDegrees ~/ 90;
        image = await Isolate.run(() => ImageCodec.rotateQuarterTurns(page, turns));
        changed = true;
      }
    }

    final preprocess = options.preprocess;
    final source = image;
    final prepared = await Isolate.run(() {
      var displayed = source;
      var deskewed = false;
      if (preprocess.deskew) {
        final result = Preprocessor.deskew(source);
        deskewed = result.deskewAngle != 0;
        displayed = result.image;
      }
      final input = Preprocessor.run(displayed, preprocess.copyWith(deskew: false));
      return (displayed: displayed, deskewed: deskewed, input: input);
    });
    if (prepared.deskewed) changed = true;
    if (cancelToken?.isCancelled ?? false) throw const OcrCancelledException();

    final raw = await _engine.recognize(
      prepared.input.image,
      OcrRequest(
        models: options.models,
        options: OcrOptions(segmentation: options.segmentation),
      ),
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
    final displayed = prepared.displayed;
    final result = raw
        .scaled(
          1 / prepared.input.scale,
          imageWidth: displayed.width,
          imageHeight: displayed.height,
        )
        .copyWith(elapsed: stopwatch.elapsed);
    return PageOcrOutcome(result: result, updatedPage: changed ? displayed : null, osd: osd);
  }

  // OSD needs enough text to be meaningful; failure just means "leave the page as is".
  Future<OsdResult?> _safeOsd(OcrImage image) async {
    try {
      return await _engine.detectOrientationScript(image);
    } on OcrException {
      return null;
    }
  }
}

@Riverpod(keepAlive: true)
OcrService ocrService(Ref ref) =>
    OcrService(ref.watch(ocrEngineProvider), () => ref.read(bundledModelsProvider.future));
