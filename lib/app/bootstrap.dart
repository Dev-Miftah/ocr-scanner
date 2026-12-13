import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ocr_scanner/core/providers/shared_preferences_provider.dart';
import 'package:ocr_scanner/core/storage/app_paths.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);
  final (prefs, paths) = await (SharedPreferences.getInstance(), AppPaths.resolve()).wait;
  return ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appPathsProvider.overrideWithValue(paths),
    ],
  );
}

// Bundled fonts aren't Dart packages, so their OFL notices must be registered by hand.
Stream<LicenseEntry> _fontLicenses() async* {
  yield LicenseEntryWithLineBreaks([
    'Inter',
  ], await rootBundle.loadString('assets/fonts/Inter-OFL.txt'));
  yield LicenseEntryWithLineBreaks([
    'Noto Sans Bengali',
  ], await rootBundle.loadString('assets/fonts/OFL.txt'));
}
