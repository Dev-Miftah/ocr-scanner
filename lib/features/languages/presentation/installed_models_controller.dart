import 'package:ocr_scanner/features/languages/data/model_store.dart';
import 'package:ocr_scanner/features/languages/domain/installed_model.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:ocr_scanner/features/ocr/data/bundled_models_installer.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'installed_models_controller.g.dart';

@Riverpod(keepAlive: true)
class InstalledModelsController extends _$InstalledModelsController {
  @override
  Future<List<InstalledModel>> build() async {
    await ref.watch(bundledModelsProvider.future);
    return await ref.watch(modelStoreProvider).list();
  }

  Future<void> delete(InstalledModel model) async {
    if (model.bundled) return;
    await ref.read(modelStoreProvider).delete(model.id, model.quality);
    await ref.read(settingsControllerProvider.notifier).removeOcrLanguage(model.selection);
    ref.invalidateSelf();
    await future;
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

extension InstalledModelsX on List<InstalledModel> {
  InstalledModel? find(String id, ModelQuality quality) {
    for (final m in this) {
      if (m.id == id && (m.quality == quality || m.bundled)) return m;
    }
    return null;
  }

  // Bundled models count as installed for any requested quality.
  bool isInstalled(String id, ModelQuality quality) => find(id, quality) != null;
}
