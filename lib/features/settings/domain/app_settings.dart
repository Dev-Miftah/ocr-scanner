import 'package:material_ui/material_ui.dart';

@immutable
class AppSettings {
  const new({this.themeMode = ThemeMode.system, this.localeCode, this.dynamicColor = true});

  final ThemeMode themeMode;

  // null follows the system locale.
  final String? localeCode;
  final bool dynamicColor;

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? Function()? localeCode,
    bool? dynamicColor,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    localeCode: localeCode != null ? localeCode() : this.localeCode,
    dynamicColor: dynamicColor ?? this.dynamicColor,
  );
}
