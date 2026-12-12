import 'dart:io';
import 'dart:typed_data';

import 'package:ocr_scanner/core/storage/app_paths.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'page_source_store.g.dart';

// Holds the normalised source images of the scan being edited. Saved documents (M5) move
// their files out of here, so clearing it never touches the library.
class PageSourceStore {
  const new(this.directory);

  final Directory directory;

  Future<String> write(String id, Uint8List jpeg) async {
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, '$id.jpg'));
    await file.writeAsBytes(jpeg, flush: true);
    return file.path;
  }

  Future<void> delete(String path) async {
    if (!p.isWithin(directory.path, path)) return;
    final file = File(path);
    if (file.existsSync()) await file.delete();
  }

  Future<void> clear() async {
    if (directory.existsSync()) await directory.delete(recursive: true);
  }
}

@Riverpod(keepAlive: true)
PageSourceStore pageSourceStore(Ref ref) =>
    PageSourceStore(Directory(p.join(ref.watch(appPathsProvider).temp.path, 'session')));
