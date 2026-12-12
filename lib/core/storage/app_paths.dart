import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_paths.g.dart';

class AppPaths {
  const new(this.root, this.temp);

  static Future<AppPaths> resolve() async {
    final root = await getApplicationSupportDirectory();
    final temp = await getTemporaryDirectory();
    final paths = AppPaths(root, Directory(p.join(temp.path, 'ocr_scanner')));
    for (final dir in [paths.tessdata, paths.documents, paths.temp]) {
      await dir.create(recursive: true);
    }
    return paths;
  }

  final Directory root;
  final Directory temp;

  Directory get tessdata => Directory(p.join(root.path, 'tessdata'));
  Directory get documents => Directory(p.join(root.path, 'documents'));
  String get database => p.join(root.path, 'ocr_scanner.sqlite');
}

@Riverpod(keepAlive: true)
AppPaths appPaths(Ref ref) => throw UnimplementedError('appPathsProvider must be overridden');
