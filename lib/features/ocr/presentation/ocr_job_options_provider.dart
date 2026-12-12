import 'package:ocr_scanner/features/languages/presentation/installed_models_controller.dart';
import 'package:ocr_scanner/features/languages/presentation/ocr_models_resolver.dart';
import 'package:ocr_scanner/features/ocr/domain/ocr_job.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ocr_job_options_provider.g.dart';

// Default OCR options from settings; throws ModelMissingFailure if a chosen model is not installed.
@riverpod
Future<OcrJobOptions> defaultOcrJobOptions(Ref ref) async {
  final settings = ref.watch(settingsControllerProvider);
  final installed = await ref.watch(installedModelsControllerProvider.future);
  return OcrJobOptions(
    models: resolveTesseractModels(settings.ocrLanguages, installed),
    segmentation: settings.segmentation,
    preprocess: settings.preprocess,
    autoRotate: settings.autoRotate,
  );
}
