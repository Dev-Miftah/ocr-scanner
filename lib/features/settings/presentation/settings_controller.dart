import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:ocr_scanner/features/settings/data/settings_repository.dart';
import 'package:ocr_scanner/features/settings/domain/app_settings.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_controller.g.dart';

@Riverpod(keepAlive: true)
class SettingsController extends _$SettingsController {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> setThemeMode(ThemeMode mode) => _update(state.copyWith(themeMode: mode));

  Future<void> setLocaleCode(String? code) => _update(state.copyWith(localeCode: () => code));

  Future<void> setDynamicColor({required bool enabled}) =>
      _update(state.copyWith(dynamicColor: enabled));

  Future<void> setOcrLanguages(List<LanguageSelection> languages) {
    if (languages.isEmpty) return Future.value();
    return _update(state.copyWith(ocrLanguages: languages));
  }

  Future<void> setDownloadQuality(ModelQuality quality) =>
      _update(state.copyWith(downloadQuality: quality));

  Future<void> setSegmentation(PageSegmentation segmentation) =>
      _update(state.copyWith(segmentation: segmentation));

  Future<void> setPreprocess(PreprocessOptions options) =>
      _update(state.copyWith(preprocess: options));

  Future<void> setAutoRotate({required bool enabled}) =>
      _update(state.copyWith(autoRotate: enabled));

  Future<void> setDefaultFilter(ImageFilter filter) =>
      _update(state.copyWith(defaultFilter: filter));

  Future<void> setAutoCapture({required bool enabled}) =>
      _update(state.copyWith(autoCapture: enabled));

  Future<void> setLowConfidenceThreshold(int value) =>
      _update(state.copyWith(lowConfidenceThreshold: value.clamp(0, 100)));

  // Drops languages whose model was deleted, keeping at least English.
  Future<void> removeOcrLanguage(LanguageSelection selection) {
    final next = state.ocrLanguages.where((l) => l != selection).toList();
    return _update(
      state.copyWith(
        ocrLanguages: next.isEmpty ? const [LanguageSelection('eng', ModelQuality.fast)] : next,
      ),
    );
  }

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }
}
