import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app.dart';
import 'package:ocr_scanner/core/widgets/app_logo.dart';
import 'package:ocr_scanner/features/library/presentation/library_controller.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

import '../helpers/pump_app.dart';

// The library reads from the database, which widget tests don't open.
final Override _noDocuments = documentSummariesProvider.overrideWith(
  (ref) => Stream.value(const []),
);

void main() {
  testWidgets('starts on the library and opens settings', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...await baseOverrides(), _noDocuments],
        child: const OcrScannerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('OCR Scanner'), findsOneWidget);
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.text('Scan your first document'), findsOneWidget);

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
        overrides: [
          ...await baseOverrides({'settings.locale': 'bn'}),
          _noDocuments,
        ],
        child: const OcrScannerApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ওসিআর স্ক্যানার'), findsWidgets);
  });
}
