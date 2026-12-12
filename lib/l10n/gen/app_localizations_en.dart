// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OCR Scanner';

  @override
  String get libraryTitle => 'Documents';

  @override
  String get libraryEmptyTitle => 'No documents yet';

  @override
  String get libraryEmptyBody => 'Scan a page or import an image or PDF to get started.';

  @override
  String get actionScan => 'Scan';

  @override
  String get actionSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsDynamicColor => 'Dynamic colour';

  @override
  String get settingsDynamicColorSubtitle => 'Use colours from your wallpaper (Android 12+)';

  @override
  String get settingsAppLanguage => 'App language';

  @override
  String get appLanguageSystem => 'System default';

  @override
  String get settingsAbout => 'About';

  @override
  String get aboutDescription =>
      'An offline, open-source document scanner with on-device OCR in more than 100 languages. Nothing leaves your device.';

  @override
  String get aboutSourceCode => 'Source code';

  @override
  String get aboutLicences => 'Open-source licences';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }
}
