import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/core/providers/shared_preferences_provider.dart';
import 'package:ocr_scanner/features/settings/domain/app_settings.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_repository.g.dart';

class SettingsRepository {
  new(this._prefs);

  final SharedPreferences _prefs;

  static const _themeModeKey = 'settings.themeMode';
  static const _localeKey = 'settings.locale';
  static const _dynamicColorKey = 'settings.dynamicColor';

  AppSettings load() {
    const defaults = AppSettings();
    return AppSettings(
      themeMode:
          ThemeMode.values.asNameMap()[_prefs.getString(_themeModeKey)] ?? defaults.themeMode,
      localeCode: _prefs.getString(_localeKey),
      dynamicColor: _prefs.getBool(_dynamicColorKey) ?? defaults.dynamicColor,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_themeModeKey, settings.themeMode.name);
    final locale = settings.localeCode;
    if (locale == null) {
      await _prefs.remove(_localeKey);
    } else {
      await _prefs.setString(_localeKey, locale);
    }
    await _prefs.setBool(_dynamicColorKey, settings.dynamicColor);
  }
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SettingsRepository(ref.watch(sharedPreferencesProvider));
