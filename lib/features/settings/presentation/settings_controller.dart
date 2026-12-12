import 'package:material_ui/material_ui.dart';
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

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }
}
