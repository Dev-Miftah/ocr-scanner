import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/app.dart';
import 'package:ocr_scanner/app/bootstrap.dart';
import 'package:ocr_scanner/app/router.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/features/library/data/document_repository.dart';
import 'package:ocr_scanner/features/library/presentation/document_screen.dart';
import 'package:path/path.dart' as p;

import 'fixtures.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    final deadline = DateTime.now().add(const Duration(minutes: 2));
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) fail('Timed out waiting for $finder');
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  final documentEditor = find.descendant(
    of: find.byType(DocumentScreen),
    matching: find.byType(TextField),
  );

  String editorText(WidgetTester tester) =>
      tester.widget<TextField>(documentEditor).controller!.text;

  testWidgets('a recognised page is saved, listed in history and reopens', (tester) async {
    final container = await bootstrap();
    addTearDown(container.dispose);
    final repository = container.read(documentRepositoryProvider);
    final image = File(p.join(Directory.systemTemp.path, 'library_flow.png'))
      ..writeAsBytesSync(base64Decode(engSamplePngBase64));

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const OcrScannerApp()),
    );
    await tester.pumpAndSettle();

    unawaited(container.read(routerProvider).push(AppRoutes.quickOcr, extra: image.path));
    await pumpUntil(tester, documentEditor);
    expect(ErrorRates.compute(engSampleText, editorText(tester)).cer, lessThan(0.05));

    final [saved, ...] = await repository.watchSummaries(query: 'quick brown fox').first;
    addTearDown(() async {
      await repository.delete(saved.id);
      await repository.purgeFiles(saved.id);
    });

    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    final card = find.byKey(ValueKey(saved.id));
    await tester.scrollUntilVisible(card, 200, scrollable: find.byType(Scrollable).first);
    expect(card, findsOneWidget);

    await tester.tap(card);
    await pumpUntil(tester, documentEditor);
    expect(editorText(tester), contains('quick brown fox'));
  });
}
