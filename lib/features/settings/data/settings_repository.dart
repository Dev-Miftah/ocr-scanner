import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/providers/shared_preferences_provider.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:ocr_scanner/features/settings/domain/app_settings.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_repository.g.dart';

class SettingsRepository {
  const new(this._prefs);

  final SharedPreferences _prefs;

  static const _themeMode = 'settings.themeMode';
  static const _locale = 'settings.locale';
  static const _dynamicColor = 'settings.dynamicColor';
  static const _ocrLanguages = 'settings.ocrLanguages';
  static const _downloadQuality = 'settings.downloadQuality';
  static const _segmentation = 'settings.segmentation';
  static const _preprocess = 'settings.preprocess';
  static const _autoRotate = 'settings.autoRotate';
  static const _defaultFilter = 'settings.defaultFilter';
  static const _autoCapture = 'settings.autoCapture';
  static const _lowConfidence = 'settings.lowConfidenceThreshold';

  AppSettings load() {
    const d = AppSettings();
    final languages = _prefs.getStringList(_ocrLanguages);
    final preprocess = _prefs.getString(_preprocess);
    return AppSettings(
      themeMode: ThemeMode.values.asNameMap()[_prefs.getString(_themeMode)] ?? d.themeMode,
      localeCode: _prefs.getString(_locale),
      dynamicColor: _prefs.getBool(_dynamicColor) ?? d.dynamicColor,
      ocrLanguages: languages == null || languages.isEmpty
          ? d.ocrLanguages
          : [for (final l in languages) LanguageSelection.parse(l)],
      downloadQuality: ModelQuality.parse(_prefs.getString(_downloadQuality)),
      segmentation:
          PageSegmentation.values.asNameMap()[_prefs.getString(_segmentation)] ?? d.segmentation,
      preprocess: preprocess == null
          ? d.preprocess
          : PreprocessOptions.fromJson(jsonDecode(preprocess) as Map<String, dynamic>),
      autoRotate: _prefs.getBool(_autoRotate) ?? d.autoRotate,
      defaultFilter:
          ImageFilter.values.asNameMap()[_prefs.getString(_defaultFilter)] ?? d.defaultFilter,
      autoCapture: _prefs.getBool(_autoCapture) ?? d.autoCapture,
      lowConfidenceThreshold: _prefs.getInt(_lowConfidence) ?? d.lowConfidenceThreshold,
    );
  }

  Future<void> save(AppSettings s) async {
    final locale = s.localeCode;
    await Future.wait([
      _prefs.setString(_themeMode, s.themeMode.name),
      if (locale == null) _prefs.remove(_locale) else _prefs.setString(_locale, locale),
      _prefs.setBool(_dynamicColor, s.dynamicColor),
      _prefs.setStringList(_ocrLanguages, [for (final l in s.ocrLanguages) l.encode()]),
      _prefs.setString(_downloadQuality, s.downloadQuality.name),
      _prefs.setString(_segmentation, s.segmentation.name),
      _prefs.setString(_preprocess, jsonEncode(s.preprocess.toJson())),
      _prefs.setBool(_autoRotate, s.autoRotate),
      _prefs.setString(_defaultFilter, s.defaultFilter.name),
      _prefs.setBool(_autoCapture, s.autoCapture),
      _prefs.setInt(_lowConfidence, s.lowConfidenceThreshold),
    ]);
  }
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SettingsRepository(ref.watch(sharedPreferencesProvider));
