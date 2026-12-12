import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ocr_scanner/core/providers/shared_preferences_provider.dart';
import 'package:ocr_scanner/core/storage/app_paths.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (prefs, paths) = await (SharedPreferences.getInstance(), AppPaths.resolve()).wait;
  return ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appPathsProvider.overrideWithValue(paths),
    ],
  );
}
