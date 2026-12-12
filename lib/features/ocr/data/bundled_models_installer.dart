import 'dart:io';

import 'package:flutter/services.dart';
import 'package:ocr_scanner/core/storage/app_paths.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bundled_models_installer.g.dart';

// Tesseract reads models from the filesystem, so bundled assets are copied out once.
class BundledModelsInstaller {
  const new(this._bundle, this._tessdata);

  static const models = ['eng', 'osd'];

  final AssetBundle _bundle;
  final Directory _tessdata;

  Future<void> ensureInstalled() async {
    await _tessdata.create(recursive: true);
    for (final model in models) {
      final data = await _bundle.load('assets/tessdata/$model.traineddata');
      final target = File(p.join(_tessdata.path, '$model.traineddata'));
      if (target.existsSync() && target.lengthSync() == data.lengthInBytes) continue;
      final temp = File('${target.path}.part');
      await temp.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
      await temp.rename(target.path);
    }
  }
}

@Riverpod(keepAlive: true)
Future<void> bundledModels(Ref ref) =>
    BundledModelsInstaller(rootBundle, ref.watch(appPathsProvider).tessdata).ensureInstalled();
