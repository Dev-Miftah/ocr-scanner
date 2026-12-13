import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/database/app_database.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/core/storage/app_paths.dart';
import 'package:ocr_scanner/core/utils/ids.dart';
import 'package:ocr_scanner/features/library/domain/document.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_repository.g.dart';

// Opaque snapshot of a deleted document, handed back to [DocumentRepository.restore] for undo.
final class DeletedDocument {
  const new(this.document, this.pages);

  final DocumentRow document;
  final List<PageRow> pages;

  String get id => document.id;
}

class DocumentRepository {
  new(this._db, this._root, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _snippetLength = 280;
  static const _thumbnailSize = 320;
  static const _imageQuality = 92;
  static const _thumbnailQuality = 80;
  static const _languageSeparator = '+';

  // Orphans younger than this may belong to a save that hasn't written its row yet.
  static const _orphanGrace = Duration(minutes: 10);

  final AppDatabase _db;
  final Directory _root;
  final DateTime Function() _clock;

  // [from] is inclusive and [to] exclusive; both compare against the date each card shows.
  Stream<List<DocumentSummary>> watchSummaries({
    String query = '',
    DateTime? from,
    DateTime? to,
    bool includeUntitled = false,
  }) {
    final d = _db.documents;
    final pg = _db.pages;
    final snippet = pg.content.substr(1, _snippetLength);
    final select =
        _db.selectOnly(d).join([
            innerJoin(pg, pg.documentId.equalsExp(d.id) & pg.position.equals(0), useColumns: false),
          ])
          ..addColumns([
            d.id,
            d.title,
            d.createdAt,
            d.updatedAt,
            snippet,
            pg.thumbnailPath,
            pg.languages,
            pg.meanConfidence,
            pg.wordCount,
          ])
          ..orderBy([OrderingTerm.desc(d.updatedAt)]);

    final conditions = <Expression<bool>>[
      if (from != null) d.updatedAt.isBiggerOrEqualValue(from),
      if (to != null) d.updatedAt.isSmallerThanValue(to),
    ];
    final term = query.trim();
    if (term.isNotEmpty) {
      final pattern = '%${_escapeLike(term)}%';
      final matched = _db.alias(_db.pages, 'matched');
      final inPages = _db.selectOnly(matched)
        ..addColumns([matched.id])
        ..where(
          matched.documentId.equalsExp(d.id) & matched.content.like(pattern, escapeChar: r'\'),
        );
      conditions.add(
        Expression.or([
          d.title.like(pattern, escapeChar: r'\'),
          existsQuery(inPages),
          if (includeUntitled) d.title.equals(''),
        ]),
      );
    }
    if (conditions.isNotEmpty) select.where(Expression.and(conditions));

    return select.watch().map(
      (rows) => [
        for (final row in rows)
          DocumentSummary(
            id: row.read(d.id)!,
            title: row.read(d.title)!,
            snippet: row.read(snippet) ?? '',
            thumbnailPath: _absolute(row.read(pg.thumbnailPath)!),
            createdAt: row.read(d.createdAt)!,
            updatedAt: row.read(d.updatedAt)!,
            languages: _splitLanguages(row.read(pg.languages)!),
            meanConfidence: row.read(pg.meanConfidence)!,
            wordCount: row.read(pg.wordCount)!,
          ),
      ],
    );
  }

  Future<RecognisedDocument?> find(String id) async {
    final document = await (_db.select(
      _db.documents,
    )..where((d) => d.id.equals(id))).getSingleOrNull();
    if (document == null) return null;
    final pages =
        await (_db.select(_db.pages)
              ..where((pg) => pg.documentId.equals(id))
              ..orderBy([(pg) => OrderingTerm.asc(pg.position)]))
            .get();
    return RecognisedDocument(
      id: document.id,
      title: document.title,
      createdAt: document.createdAt,
      updatedAt: document.updatedAt,
      pages: [
        for (final row in pages)
          RecognisedPage(
            id: row.id,
            position: row.position,
            imagePath: _absolute(row.imagePath),
            thumbnailPath: _absolute(row.thumbnailPath),
            text: row.content,
            result: OcrPageResult.fromJson(jsonDecode(row.resultJson) as Map<String, dynamic>),
          ),
      ],
    );
  }

  // [imageBytes] is any encoded image whose pixels the word boxes in [result] refer to.
  Future<String> create({required Uint8List imageBytes, required OcrPageResult result}) async {
    final id = newId();
    final pageId = newId();
    final dir = Directory(p.join(_root.path, id));
    await dir.create(recursive: true);
    try {
      final files = await _writeImages(dir, imageBytes);
      final now = _clock();
      await _db.transaction(() async {
        await _db
            .into(_db.documents)
            .insert(
              DocumentsCompanion.insert(
                id: id,
                title: titleFromText(result.text),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await _db
            .into(_db.pages)
            .insert(
              PagesCompanion.insert(
                id: pageId,
                documentId: id,
                position: 0,
                imagePath: files.image,
                thumbnailPath: files.thumbnail,
                content: result.text,
                resultJson: jsonEncode(result.toJson()),
                languages: languagesOf(result.models).join(_languageSeparator),
                meanConfidence: result.meanConfidence,
                wordCount: result.words.length,
              ),
            );
      });
      return id;
    } on Object {
      await _deleteQuietly(dir);
      rethrow;
    }
  }

  Future<void> updateText(String documentId, String pageId, String text) =>
      _db.transaction(() async {
        await (_db.update(
          _db.pages,
        )..where((pg) => pg.id.equals(pageId))).write(PagesCompanion(content: Value(text)));
        await _touch(documentId);
      });

  Future<void> rename(String documentId, String title) =>
      (_db.update(_db.documents)..where((d) => d.id.equals(documentId))).write(
        DocumentsCompanion(title: Value(title.trim()), updatedAt: Value(_clock())),
      );

  // Re-recognition replaces the text as well: edits made against the old result no longer line up.
  Future<RecognisedPage> replaceResult(
    String documentId,
    RecognisedPage page, {
    required OcrPageResult result,
    Uint8List? imageBytes,
  }) async {
    final dir = Directory(p.join(_root.path, documentId));
    final files = imageBytes == null ? null : await _writeImages(dir, imageBytes);
    await _db.transaction(() async {
      await (_db.update(_db.pages)..where((pg) => pg.id.equals(page.id))).write(
        PagesCompanion(
          content: Value(result.text),
          resultJson: Value(jsonEncode(result.toJson())),
          languages: Value(languagesOf(result.models).join(_languageSeparator)),
          meanConfidence: Value(result.meanConfidence),
          wordCount: Value(result.words.length),
          imagePath: files == null ? const Value.absent() : Value(files.image),
          thumbnailPath: files == null ? const Value.absent() : Value(files.thumbnail),
        ),
      );
      await _touch(documentId);
    });
    if (files != null) {
      await _deleteQuietly(File(page.imagePath));
      await _deleteQuietly(File(page.thumbnailPath));
    }
    return page.copyWith(
      text: result.text,
      result: result,
      imagePath: files == null ? null : _absolute(files.image),
      thumbnailPath: files == null ? null : _absolute(files.thumbnail),
    );
  }

  // Files stay on disk so the deletion can be undone; call [purgeFiles] once that's no longer possible.
  Future<DeletedDocument?> delete(String documentId) => _db.transaction(() async {
    final document = await (_db.select(
      _db.documents,
    )..where((d) => d.id.equals(documentId))).getSingleOrNull();
    if (document == null) return null;
    final pages = await (_db.select(
      _db.pages,
    )..where((pg) => pg.documentId.equals(documentId))).get();
    await (_db.delete(_db.documents)..where((d) => d.id.equals(documentId))).go();
    return DeletedDocument(document, pages);
  });

  Future<void> restore(DeletedDocument deleted) => _db.transaction(() async {
    await _db.into(_db.documents).insertOnConflictUpdate(deleted.document);
    for (final page in deleted.pages) {
      await _db.into(_db.pages).insertOnConflictUpdate(page);
    }
  });

  Future<void> purgeFiles(String documentId) async {
    if (await _exists(documentId)) return;
    await _deleteQuietly(Directory(p.join(_root.path, documentId)));
  }

  // Cleans up after deletions whose undo window was cut short by the app closing.
  Future<void> purgeOrphanFiles() async {
    if (!_root.existsSync()) return;
    final ids = {for (final row in await _db.select(_db.documents).get()) row.id};
    final cutoff = _clock().subtract(_orphanGrace);
    await for (final entry in _root.list()) {
      if (entry is! Directory || ids.contains(p.basename(entry.path))) continue;
      if (entry.statSync().modified.isAfter(cutoff)) continue;
      await _deleteQuietly(entry);
    }
  }

  Future<bool> _exists(String documentId) async =>
      await (_db.select(_db.documents)..where((d) => d.id.equals(documentId))).getSingleOrNull() !=
      null;

  Future<void> _touch(String documentId) => (_db.update(
    _db.documents,
  )..where((d) => d.id.equals(documentId))).write(DocumentsCompanion(updatedAt: Value(_clock())));

  // Fresh names on every write: Flutter caches FileImage by path and would show the old pixels.
  Future<({String image, String thumbnail})> _writeImages(Directory dir, Uint8List bytes) async {
    final (image, thumbnail) = await _encodeImages(bytes);
    final stem = newId();
    final imageName = 'page_$stem.jpg';
    final thumbnailName = 'thumb_$stem.jpg';
    await File(p.join(dir.path, imageName)).writeAsBytes(image, flush: true);
    await File(p.join(dir.path, thumbnailName)).writeAsBytes(thumbnail, flush: true);
    final folder = p.basename(dir.path);
    return (image: p.join(folder, imageName), thumbnail: p.join(folder, thumbnailName));
  }

  // Static so the isolate closure captures only its argument, never `this`.
  // JPEG input is stored as is: re-encoding would only lose quality.
  static Future<(Uint8List, Uint8List)> _encodeImages(Uint8List bytes) => Isolate.run(() {
    final image = ImageCodec.decode(bytes);
    final isJpeg = bytes.length > 2 && bytes[0] == 0xFF && bytes[1] == 0xD8;
    return (
      isJpeg ? bytes : ImageCodec.encodeJpeg(image, quality: _imageQuality),
      ImageCodec.encodeJpeg(
        ImageCodec.resizeToFit(image, _thumbnailSize),
        quality: _thumbnailQuality,
      ),
    );
  });

  String _absolute(String relative) => p.join(_root.path, relative);

  static List<String> _splitLanguages(String joined) =>
      joined.isEmpty ? const [] : joined.split(_languageSeparator);

  static String _escapeLike(String term) =>
      term.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  static Future<void> _deleteQuietly(FileSystemEntity entity) async {
    try {
      if (entity.existsSync()) await entity.delete(recursive: true);
    } on FileSystemException {
      // Best effort: a leftover file is harmless and purgeOrphanFiles retries directories.
    }
  }
}

@Riverpod(keepAlive: true)
DocumentRepository documentRepository(Ref ref) {
  final repository = DocumentRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(appPathsProvider).documents,
  );
  unawaited(
    repository.purgeOrphanFiles().catchError(
      (Object e, StackTrace stack) => reportError(e, stack, context: 'while purging orphan files'),
    ),
  );
  return repository;
}
