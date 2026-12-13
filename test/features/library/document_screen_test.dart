import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/features/library/data/document_repository.dart';
import 'package:ocr_scanner/features/library/domain/document.dart';
import 'package:ocr_scanner/features/library/presentation/document_screen.dart';

import '../../helpers/pump_app.dart';

const _word = OcrWord(
  text: 'Invoice',
  box: OcrBox(0, 0, 10, 10),
  confidence: 93,
  block: 0,
  paragraph: 0,
  line: 0,
);

final _document = RecognisedDocument(
  id: 'doc-1',
  title: 'Invoice 2041',
  createdAt: DateTime(2026, 12, 13, 9),
  updatedAt: DateTime(2026, 12, 13, 9),
  pages: const [
    RecognisedPage(
      id: 'page-1',
      position: 0,
      imagePath: 'packages/ocr_kit/test/fixtures/eng.png',
      thumbnailPath: 'packages/ocr_kit/test/fixtures/eng.png',
      text: 'Invoice 2041',
      result: OcrPageResult(
        text: 'Invoice 2041',
        words: [_word],
        meanConfidence: 93,
        imageWidth: 100,
        imageHeight: 40,
        models: ['eng', 'fast/ben'],
        engine: 'test',
      ),
    ),
  ],
);

class _FakeRepository extends Fake implements DocumentRepository {
  final texts = <String>[];
  final titles = <String>[];

  @override
  Future<RecognisedDocument?> find(String id) async => id == _document.id ? _document : null;

  @override
  Future<void> updateText(String documentId, String pageId, String text) async => texts.add(text);

  @override
  Future<void> rename(String documentId, String title) async => titles.add(title);
}

void main() {
  late _FakeRepository repository;

  setUp(() => repository = _FakeRepository());

  Future<void> pump(WidgetTester tester, {String id = 'doc-1'}) async {
    await tester.pumpLocalized(
      DocumentScreen(documentId: id),
      overrides: [documentRepositoryProvider.overrideWithValue(repository)],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the title, quality and languages of the document', (tester) async {
    await pump(tester);

    expect(find.widgetWithText(AppBar, 'Invoice 2041'), findsOneWidget);
    expect(find.text('93% confidence'), findsOneWidget);
    expect(find.text('1 word'), findsOneWidget);
    expect(find.text('eng + ben'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Invoice 2041'), findsOneWidget);
  });

  testWidgets('edits are saved after a short pause, not per keystroke', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), 'Invoice 2042');
    await tester.enterText(find.byType(TextField), 'Invoice 2043');
    expect(repository.texts, isEmpty);

    await tester.pump(const Duration(milliseconds: 700));
    expect(repository.texts, ['Invoice 2043']);
  });

  testWidgets('copies the current text', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pump(tester);

    await tester.tap(find.text('Copy text'));
    await tester.pumpAndSettle();

    expect(copied, 'Invoice 2041');
    expect(find.text('Copied to clipboard'), findsOneWidget);
  });

  testWidgets('renames from the menu', (tester) async {
    await pump(tester);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Tax form');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.titles, ['Tax form']);
    expect(find.widgetWithText(AppBar, 'Tax form'), findsOneWidget);
  });

  testWidgets('explains when the document no longer exists', (tester) async {
    await pump(tester, id: 'gone');

    expect(find.text('This document no longer exists.'), findsOneWidget);
  });
}
