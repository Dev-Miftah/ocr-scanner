import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/features/editor/data/page_render_service.dart';
import 'package:ocr_scanner/features/editor/presentation/editor_screen.dart';
import 'package:ocr_scanner/features/scanner/data/page_importer.dart';
import 'package:ocr_scanner/features/scanner/data/page_source_store.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/scan_fakes.dart';

final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg==',
);

void main() {
  late ProviderContainer container;

  ScanSession session() => container.read(scanSessionControllerProvider);

  Future<void> pumpEditor(WidgetTester tester, List<String> files) async {
    await tester.pumpLocalized(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const EditorScreen())),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      overrides: [
        pageImporterProvider.overrideWithValue(FakePageImporter()),
        pageSourceStoreProvider.overrideWithValue(FakeStore()),
        pagePreviewProvider.overrideWith((ref, args) => _pixel),
      ],
    );
    container = ProviderScope.containerOf(tester.element(find.text('open')));
    await container.read(scanSessionControllerProvider.notifier).importFiles(files);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the pages and edits the current one', (tester) async {
    await pumpEditor(tester, ['a.jpg', 'b.pdf']);
    expect(find.text('3 pages'), findsOneWidget);
    expect(find.text('Recognise text'), findsOneWidget);

    await tester.tap(find.text('Rotate'));
    await tester.pump();
    expect(session().pages.first.quarterTurns, 1);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this page?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('2 pages'), findsOneWidget);
    expect(session().pages.map((p) => p.id), ['b.pdf#0', 'b.pdf#1']);
  });

  testWidgets('applies a filter to every page from the sheet', (tester) async {
    await pumpEditor(tester, ['a.jpg', 'b.jpg']);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Apply to all pages'));
    await tester.pump();
    await tester.tap(find.text('Black & white'));
    await tester.pump();
    expect(session().pages.map((p) => p.filter).toSet(), {ImageFilter.blackWhite});
  });

  testWidgets('asks before discarding unsaved pages', (tester) async {
    await pumpEditor(tester, ['a.jpg']);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard this scan?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsNothing);
    expect(session().pages, isEmpty);
  });
}
