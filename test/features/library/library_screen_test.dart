import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/core/database/app_database.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/library/data/document_repository.dart';
import 'package:ocr_scanner/features/library/domain/document.dart';
import 'package:ocr_scanner/features/library/presentation/library_screen.dart';

import '../../helpers/pump_app.dart';

DocumentSummary _summary(String id, String title, String text, {double confidence = 92}) =>
    DocumentSummary(
      id: id,
      title: title,
      snippet: text,
      thumbnailPath: '/missing/$id.jpg',
      createdAt: DateTime(2026, 12, 1, 9),
      updatedAt: DateTime(2026, 12, 1, 9),
      languages: const ['eng'],
      meanConfidence: confidence,
      wordCount: text.split(' ').length,
    );

class _FakeRepository extends Fake implements DocumentRepository {
  new(List<DocumentSummary> documents) : _documents = [...documents];

  final List<DocumentSummary> _documents;
  final _removed = <String, (int, DocumentSummary)>{};
  final _changes = StreamController<void>.broadcast();
  final purged = <String>[];

  @override
  Stream<List<DocumentSummary>> watchSummaries({String query = ''}) async* {
    final term = query.toLowerCase();
    List<DocumentSummary> matching() => [
      for (final d in _documents)
        if ('${d.title} ${d.snippet}'.toLowerCase().contains(term)) d,
    ];
    yield matching();
    await for (final _ in _changes.stream) {
      yield matching();
    }
  }

  @override
  Future<DeletedDocument?> delete(String documentId) async {
    final index = _documents.indexWhere((d) => d.id == documentId);
    final document = _documents.removeAt(index);
    _removed[documentId] = (index, document);
    _changes.add(null);
    return DeletedDocument(
      DocumentRow(
        id: documentId,
        title: document.title,
        createdAt: document.createdAt,
        updatedAt: document.updatedAt,
      ),
      const [],
    );
  }

  @override
  Future<void> restore(DeletedDocument deleted) async {
    final (index, document) = _removed.remove(deleted.id)!;
    _documents.insert(index, document);
    _changes.add(null);
  }

  @override
  Future<void> purgeFiles(String documentId) async => purged.add(documentId);
}

void main() {
  late _FakeRepository repository;

  Future<void> pump(WidgetTester tester, List<DocumentSummary> documents) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    repository = _FakeRepository(documents);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const LibraryScreen(showCamera: false),
          routes: [
            GoRoute(
              path: 'document/:id',
              builder: (_, state) => Text('Opened ${state.pathParameters['id']}'),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await baseOverrides(),
          documentRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final invoice = _summary('a', 'Invoice 2041', 'Invoice 2041 Total due 120 EUR');
  final letter = _summary('b', 'Dear Sir', 'Dear Sir Thank you for your letter', confidence: 55);

  testWidgets('lists the history with previews and confidence', (tester) async {
    await pump(tester, [invoice, letter]);

    expect(find.text('Invoice 2041'), findsOneWidget);
    expect(find.text('Total due 120 EUR'), findsOneWidget, reason: 'preview skips the title');
    expect(find.text('92%'), findsOneWidget);
    expect(find.text('55%'), findsOneWidget);
  });

  testWidgets('shows a welcome state when there is no history', (tester) async {
    await pump(tester, []);

    expect(find.text('Scan your first document'), findsOneWidget);
    expect(find.byType(SearchBar), findsNothing);
  });

  testWidgets('swiping in either direction deletes, and Undo brings it back', (tester) async {
    await pump(tester, [invoice, letter]);

    await tester.drag(find.text('Invoice 2041'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Invoice 2041'), findsNothing);
    expect(find.text('Document deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Invoice 2041'), findsOneWidget);
    expect(repository.purged, isEmpty);

    await tester.drag(find.text('Dear Sir'), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Dear Sir'), findsNothing);
  });

  testWidgets('files are purged once the undo window closes', (tester) async {
    await pump(tester, [invoice]);

    await tester.drag(find.text('Invoice 2041'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    expect(find.text('Document deleted'), findsNothing);
    expect(repository.purged, ['a']);
  });

  testWidgets('tapping a card opens its recognised text', (tester) async {
    await pump(tester, [invoice, letter]);

    await tester.tap(find.text('Dear Sir'));
    await tester.pumpAndSettle();

    expect(find.text('Opened b'), findsOneWidget);
  });

  testWidgets('search filters the history', (tester) async {
    await pump(tester, [invoice, letter]);

    await tester.enterText(find.byType(SearchBar), 'letter');
    await tester.pumpAndSettle();
    expect(find.text('Dear Sir'), findsOneWidget);
    expect(find.text('Invoice 2041'), findsNothing);

    await tester.enterText(find.byType(SearchBar), 'zebra');
    await tester.pumpAndSettle();
    expect(find.text('No documents match “zebra”.'), findsOneWidget);
  });
}
