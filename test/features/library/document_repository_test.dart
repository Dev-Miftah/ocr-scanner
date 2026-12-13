import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/database/app_database.dart';
import 'package:ocr_scanner/features/library/data/document_repository.dart';
import 'package:ocr_scanner/features/library/domain/document.dart';

final Uint8List _image = File('packages/ocr_kit/test/fixtures/eng.png').readAsBytesSync();

OcrPageResult _result(String text, {List<String> models = const ['eng'], double confidence = 91}) =>
    OcrPageResult(
      text: text,
      words: [
        for (final (i, w) in text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).indexed)
          OcrWord(
            text: w,
            confidence: confidence,
            box: OcrBox(i * 10, 0, 8, 8),
            block: 0,
            paragraph: 0,
            line: 0,
          ),
      ],
      meanConfidence: confidence,
      imageWidth: 100,
      imageHeight: 40,
      models: models,
      engine: 'test',
    );

void main() {
  late AppDatabase db;
  late Directory root;
  late DocumentRepository repo;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 13, 9);
    db = AppDatabase(NativeDatabase.memory());
    root = Directory.systemTemp.createTempSync('documents_test');
    repo = DocumentRepository(db, root, clock: () => now);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  test('create stores the page image, thumbnail and result', () async {
    final id = await repo.create(
      imageBytes: _image,
      result: _result('Invoice 2041\nTotal due', models: ['eng', 'best/ben']),
    );

    final doc = (await repo.find(id))!;
    expect(doc.title, 'Invoice 2041');
    expect(doc.firstPage.text, 'Invoice 2041\nTotal due');
    expect(doc.firstPage.languages, ['eng', 'ben']);
    expect(doc.firstPage.result.words, hasLength(4));
    expect(File(doc.firstPage.imagePath).existsSync(), isTrue);

    final thumb = ImageCodec.decode(File(doc.firstPage.thumbnailPath).readAsBytesSync());
    expect(thumb.width > thumb.height ? thumb.width : thumb.height, lessThanOrEqualTo(320));

    final [summary] = await repo.watchSummaries().first;
    expect(summary.id, id);
    expect(summary.snippet, startsWith('Invoice 2041'));
    expect(summary.languages, ['eng', 'ben']);
    expect(summary.wordCount, 4);
  });

  test('summaries are newest first and filtered by title or text', () async {
    final receipt = await repo.create(imageBytes: _image, result: _result('Grocery receipt'));
    now = now.add(const Duration(minutes: 1));
    final letter = await repo.create(
      imageBytes: _image,
      result: _result('Dear Sir\nPlease find 100% of the invoice'),
    );

    expect([for (final s in await repo.watchSummaries().first) s.id], [letter, receipt]);
    expect([for (final s in await repo.watchSummaries(query: 'grocery').first) s.id], [receipt]);
    expect([for (final s in await repo.watchSummaries(query: 'invoice').first) s.id], [letter]);
    expect([for (final s in await repo.watchSummaries(query: '100%').first) s.id], [letter]);
    expect(await repo.watchSummaries(query: '%').first, hasLength(1));
    expect(await repo.watchSummaries(query: 'nothing').first, isEmpty);
  });

  test('summaries can be limited to a date range', () async {
    final early = await repo.create(imageBytes: _image, result: _result('Early note'));
    now = DateTime(2026, 12, 20, 9);
    final late = await repo.create(imageBytes: _image, result: _result('Late note'));

    Future<List<String>> ids({DateTime? from, DateTime? to}) async => [
      for (final s in await repo.watchSummaries(from: from, to: to).first) s.id,
    ];
    expect(await ids(from: DateTime(2026, 12, 20)), [late]);
    expect(await ids(to: DateTime(2026, 12, 20)), [early]);
    expect(await ids(from: DateTime(2026, 12, 13), to: DateTime(2026, 12, 14)), [early]);
    expect(await ids(from: DateTime(2026, 12, 21)), isEmpty);
  });

  test('untitled documents match only when asked for', () async {
    final untitled = await repo.create(imageBytes: _image, result: _result('42'));
    await repo.create(imageBytes: _image, result: _result('Receipt'));

    expect(await repo.watchSummaries(query: 'scan').first, isEmpty);
    final [match] = await repo.watchSummaries(query: 'scan', includeUntitled: true).first;
    expect(match.id, untitled);
  });

  test('editing text and renaming bump the document to the top', () async {
    final first = await repo.create(imageBytes: _image, result: _result('First page'));
    now = now.add(const Duration(minutes: 1));
    await repo.create(imageBytes: _image, result: _result('Second page'));
    now = now.add(const Duration(minutes: 1));

    final doc = (await repo.find(first))!;
    await repo.updateText(first, doc.firstPage.id, 'Corrected text');
    await repo.rename(first, '  Tax form  ');

    final updated = (await repo.find(first))!;
    expect(updated.firstPage.text, 'Corrected text');
    expect(updated.firstPage.result.text, 'First page');
    expect(updated.title, 'Tax form');
    expect((await repo.watchSummaries().first).first.id, first);
  });

  test('delete can be undone, and files are purged only once it is final', () async {
    final id = await repo.create(imageBytes: _image, result: _result('Keep me'));
    final image = File((await repo.find(id))!.firstPage.imagePath);

    final deleted = (await repo.delete(id))!;
    expect(await repo.find(id), isNull);
    expect(await repo.watchSummaries().first, isEmpty);
    expect(image.existsSync(), isTrue);

    await repo.restore(deleted);
    expect((await repo.find(id))!.firstPage.text, 'Keep me');
    await repo.purgeFiles(id);
    expect(image.existsSync(), isTrue, reason: 'a restored document keeps its files');

    await repo.delete(id);
    await repo.purgeFiles(id);
    expect(image.existsSync(), isFalse);
  });

  test('replacing the result swaps text and image files', () async {
    final id = await repo.create(imageBytes: _image, result: _result('Old text'));
    final page = (await repo.find(id))!.firstPage;

    final updated = await repo.replaceResult(
      id,
      page,
      result: _result('New text', models: ['fra']),
      imageBytes: _image,
    );

    expect(updated.text, 'New text');
    expect(updated.imagePath, isNot(page.imagePath));
    expect(File(page.imagePath).existsSync(), isFalse);
    expect(File(updated.imagePath).existsSync(), isTrue);
    final stored = (await repo.find(id))!.firstPage;
    expect(stored.text, 'New text');
    expect(stored.languages, ['fra']);
  });

  test('orphan folders are purged after the grace period', () async {
    final kept = await repo.create(imageBytes: _image, result: _result('Kept'));
    final orphan = Directory('${root.path}/orphan')..createSync();

    await repo.purgeOrphanFiles();
    expect(orphan.existsSync(), isTrue, reason: 'too recent to be sure it is abandoned');

    now = DateTime.now().add(const Duration(hours: 1));
    await repo.purgeOrphanFiles();
    expect(orphan.existsSync(), isFalse);
    expect(Directory('${root.path}/$kept').existsSync(), isTrue);
  });

  test('titles come from the first line with real words', () {
    expect(titleFromText('  \n12 / 3\nHello   world\nmore'), 'Hello world');
    expect(titleFromText('---'), '');
    expect(titleFromText('আমার সোনার বাংলা'), 'আমার সোনার বাংলা');
    final long = titleFromText('word ' * 30);
    expect(long.length, lessThanOrEqualTo(61));
    expect(long, endsWith('…'));
  });
}
