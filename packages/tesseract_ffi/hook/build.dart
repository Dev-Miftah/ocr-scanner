import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:logging/logging.dart';
import 'package:native_toolchain_cmake/native_toolchain_cmake.dart';

const _libraryName = 'tesseract_ffi';
const _assetName = 'tesseract_ffi.dart';

// Optional `hooks.user_defines.tesseract_ffi` keys in the workspace pubspec:
//   source_cache: directory holding pre-downloaded source tarballs (offline / F-Droid builds)
//   skip_build:   true to skip the native build (e.g. analysis-only CI jobs)
Future<void> main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;
    if (input.userDefines['skip_build'] == true) return;

    final logger = Logger('')
      ..level = Level.INFO
      ..onRecord.listen((r) => stderr.writeln(r.message));

    final srcDir = input.packageRoot.resolve('src/');
    output.dependencies.addAll(_nativeSources(srcDir));

    final sourceCache = input.userDefines['source_cache'] as String?;
    final installDir = input.outputDirectory.resolve('install/');

    final builder = CMakeBuilder.create(
      name: _libraryName,
      sourceDir: srcDir,
      logger: logger,
      appleArgs: const AppleBuilderArgs(enableArc: false),
      defines: {
        'CMAKE_INSTALL_PREFIX': installDir.toFilePath(),
        'CMAKE_POLICY_VERSION_MINIMUM': '3.5',
        if (sourceCache != null)
          'TFFI_SOURCE_CACHE': input.packageRoot.resolve(sourceCache).toFilePath(),
      },
    );
    await builder.run(input: input, output: output, logger: logger);

    final assets = await output.findAndAddCodeAssets(
      input,
      outDir: installDir,
      names: {_libraryName: _assetName},
      logger: logger,
    );
    if (assets.isEmpty) {
      throw StateError('tesseract_ffi: no native library found in ${installDir.toFilePath()}');
    }
  });
}

Iterable<Uri> _nativeSources(Uri srcDir) sync* {
  yield srcDir.resolve('CMakeLists.txt');
  for (final sub in ['cmake/', 'shim/']) {
    final dir = Directory.fromUri(srcDir.resolve(sub));
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is File) yield entity.uri;
    }
  }
}
