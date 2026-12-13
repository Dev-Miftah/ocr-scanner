import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';

@immutable
class AppSettings {
  const new({
    this.themeMode = ThemeMode.system,
    this.localeCode,
    this.dynamicColor = false,
    this.ocrLanguages = const [LanguageSelection('eng', ModelQuality.fast)],
    this.downloadQuality = ModelQuality.fast,
    this.segmentation = PageSegmentation.auto,
    this.preprocess = PreprocessOptions.standard,
    this.autoRotate = true,
    this.defaultFilter = ImageFilter.enhanced,
    this.autoCapture = false,
    this.lowConfidenceThreshold = 60,
  });

  final ThemeMode themeMode;

  // null follows the system locale.
  final String? localeCode;
  final bool dynamicColor;

  // Order matters: Tesseract treats the first language as primary.
  final List<LanguageSelection> ocrLanguages;
  final ModelQuality downloadQuality;
  final PageSegmentation segmentation;
  final PreprocessOptions preprocess;
  final bool autoRotate;
  final ImageFilter defaultFilter;
  final bool autoCapture;
  final int lowConfidenceThreshold;

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? Function()? localeCode,
    bool? dynamicColor,
    List<LanguageSelection>? ocrLanguages,
    ModelQuality? downloadQuality,
    PageSegmentation? segmentation,
    PreprocessOptions? preprocess,
    bool? autoRotate,
    ImageFilter? defaultFilter,
    bool? autoCapture,
    int? lowConfidenceThreshold,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    localeCode: localeCode != null ? localeCode() : this.localeCode,
    dynamicColor: dynamicColor ?? this.dynamicColor,
    ocrLanguages: ocrLanguages ?? this.ocrLanguages,
    downloadQuality: downloadQuality ?? this.downloadQuality,
    segmentation: segmentation ?? this.segmentation,
    preprocess: preprocess ?? this.preprocess,
    autoRotate: autoRotate ?? this.autoRotate,
    defaultFilter: defaultFilter ?? this.defaultFilter,
    autoCapture: autoCapture ?? this.autoCapture,
    lowConfidenceThreshold: lowConfidenceThreshold ?? this.lowConfidenceThreshold,
  );
}
