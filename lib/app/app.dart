import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/router.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/app/theme.dart';
import 'package:ocr_scanner/core/config/app_config.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/scanner/data/shared_files_source.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

class OcrScannerApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final router = ref.watch(routerProvider);
    ref.listen(sharedFilesProvider, (_, next) {
      if (next case AsyncData(value: final paths)) _openShared(ref, paths);
    });

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final useDynamic = settings.dynamicColor;
        return MaterialApp.router(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(useDynamic ? lightDynamic?.harmonized() : null),
          darkTheme: AppTheme.dark(useDynamic ? darkDynamic?.harmonized() : null),
          themeMode: settings.themeMode,
          locale: settings.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        );
      },
    );
  }

  // Shared files join the scan being edited, if any, so a share never discards work.
  void _openShared(WidgetRef ref, List<String> paths) {
    unawaited(ref.read(scanSessionControllerProvider.notifier).importFiles(paths));
    final router = ref.read(routerProvider);
    if (router.state.matchedLocation != AppRoutes.editor) unawaited(router.push(AppRoutes.editor));
  }
}
