import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';

@immutable
class OcrJobOptions {
  const new({
    this.models = const ['eng'],
    this.segmentation = PageSegmentation.auto,
    this.preprocess = PreprocessOptions.standard,
    this.autoRotate = true,
  });

  final List<String> models;
  final PageSegmentation segmentation;
  final PreprocessOptions preprocess;

  // Uses OSD to turn sideways or upside-down pages upright before recognition.
  final bool autoRotate;

  OcrJobOptions copyWith({
    List<String>? models,
    PageSegmentation? segmentation,
    PreprocessOptions? preprocess,
    bool? autoRotate,
  }) => OcrJobOptions(
    models: models ?? this.models,
    segmentation: segmentation ?? this.segmentation,
    preprocess: preprocess ?? this.preprocess,
    autoRotate: autoRotate ?? this.autoRotate,
  );
}

@immutable
class PageOcrOutcome {
  const new({required this.result, this.updatedPage, this.osd});

  final OcrPageResult result;

  // Set when the page image was rotated or deskewed; boxes in [result] refer to this image.
  final OcrImage? updatedPage;
  final OsdResult? osd;
}
