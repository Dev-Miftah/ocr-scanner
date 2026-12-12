import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('starts on the library and opens settings', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: await baseOverrides(), child: const OcrScannerApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Documents'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('theme choice is persisted', (tester) async {
    final container = ProviderContainer(overrides: await baseOverrides());
    addTearDown(container.dispose);

    await container.read(settingsControllerProvider.notifier).setThemeMode(ThemeMode.dark);

    final reloaded = ProviderContainer(
      overrides: await baseOverrides({'settings.themeMode': 'dark'}),
    );
    addTearDown(reloaded.dispose);
    expect(reloaded.read(settingsControllerProvider).themeMode, ThemeMode.dark);
  });

  testWidgets('renders in Bangla', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: await baseOverrides({'settings.locale': 'bn'}),
        child: const OcrScannerApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ডকুমেন্ট'), findsOneWidget);
  });
}
