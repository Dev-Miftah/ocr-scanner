import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/features/scanner/data/page_importer.dart';
import 'package:ocr_scanner/features/scanner/data/page_source_store.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';

ScanPage fakePage(String id, {ImageFilter filter = ImageFilter.original}) => ScanPage(
  id: id,
  sourcePath: '/tmp/$id.jpg',
  sourceWidth: 100,
  sourceHeight: 140,
  filter: filter,
);

class FakePageImporter extends Fake implements PageImporter {
  final gates = <String, Completer<void>>{};

  @override
  Stream<ScanPage> importFile(String path, {required ImageFilter filter}) async* {
    if (path == 'broken') throw const UnsupportedFormatFailure();
    await gates[path]?.future;
    final count = path.endsWith('.pdf') ? 2 : 1;
    for (var i = 0; i < count; i++) {
      yield fakePage('$path#$i', filter: filter);
    }
  }
}

class FakeStore extends Fake implements PageSourceStore {
  final deleted = <String>[];
  int cleared = 0;

  @override
  Future<void> delete(String path) async => deleted.add(path);

  @override
  Future<void> clear() async => cleared++;
}
