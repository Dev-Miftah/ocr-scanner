import 'dart:io';

import 'package:ocr_scanner/core/storage/app_paths.dart';
import 'package:ocr_scanner/features/languages/domain/installed_model.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:ocr_scanner/features/ocr/data/bundled_models_installer.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'model_store.g.dart';

// Layout: <tessdata>/{eng,osd}.traineddata (bundled) and <tessdata>/<quality>/<id>.traineddata,
// where <id> may itself contain "script/".
class ModelStore {
  const new(this.tessdata);

  static const _suffix = '.traineddata';

  final Directory tessdata;

  File fileFor(String id, ModelQuality quality) =>
      File(p.joinAll([tessdata.path, quality.name, ...'$id$_suffix'.split('/')]));

  Future<List<InstalledModel>> list() async {
    final result = <InstalledModel>[];
    for (final id in BundledModelsInstaller.models) {
      final file = File(p.join(tessdata.path, '$id$_suffix'));
      if (file.existsSync()) {
        result.add(
          InstalledModel(
            id: id,
            quality: ModelQuality.fast,
            size: file.lengthSync(),
            bundled: true,
          ),
        );
      }
    }
    for (final quality in ModelQuality.values) {
      final dir = Directory(p.join(tessdata.path, quality.name));
      if (!dir.existsSync()) continue;
      await for (final entity in dir.list(recursive: true)) {
        if (entity is! File || !entity.path.endsWith(_suffix)) continue;
        final relative = p.relative(entity.path, from: dir.path).replaceAll(r'\', '/');
        result.add(
          InstalledModel(
            id: relative.substring(0, relative.length - _suffix.length),
            quality: quality,
            size: await entity.length(),
          ),
        );
      }
    }
    return result;
  }

  Future<void> delete(String id, ModelQuality quality) async {
    final file = fileFor(id, quality);
    if (file.existsSync()) await file.delete();
  }

  Future<int> totalSize() async {
    var total = 0;
    for (final model in await list()) {
      if (!model.bundled) total += model.size;
    }
    return total;
  }
}

@Riverpod(keepAlive: true)
ModelStore modelStore(Ref ref) => ModelStore(ref.watch(appPathsProvider).tessdata);
