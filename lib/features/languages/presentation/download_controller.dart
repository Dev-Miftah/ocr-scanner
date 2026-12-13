import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/features/languages/data/language_catalog_repository.dart';
import 'package:ocr_scanner/features/languages/data/model_downloader.dart';
import 'package:ocr_scanner/features/languages/data/model_store.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:ocr_scanner/features/languages/presentation/installed_models_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'download_controller.g.dart';

enum DownloadStatus { downloading, failed }

@immutable
class DownloadTask {
  const new({required this.received, required this.total, required this.status, this.failure});

  final int received;
  final int total;
  final DownloadStatus status;
  final AppFailure? failure;

  double get fraction => total == 0 ? 0 : received / total;
}

@Riverpod(keepAlive: true)
ModelDownloader modelDownloader(Ref ref) => ModelDownloader();

// Active and failed downloads keyed by language + quality. Finished ones disappear from the map.
@Riverpod(keepAlive: true)
class DownloadController extends _$DownloadController {
  final _signals = <LanguageSelection, DownloadCancelSignal>{};

  @override
  Map<LanguageSelection, DownloadTask> build() => const {};

  Future<void> start(LanguageModel model, ModelQuality quality) async {
    final key = LanguageSelection(model.id, quality);
    if (state[key]?.status == DownloadStatus.downloading) return;
    final file = model.files[quality];
    if (file == null) return;

    final catalog = await ref.read(languageCatalogProvider.future);
    final signal = _signals[key] = DownloadCancelSignal();
    _put(key, DownloadTask(received: 0, total: file.size, status: DownloadStatus.downloading));
    var lastReported = 0;
    try {
      await ref
          .read(modelDownloaderProvider)
          .download(
            url: catalog.downloadUrl(model, quality),
            expected: file,
            target: ref.read(modelStoreProvider).fileFor(model.id, quality),
            cancel: signal,
            onProgress: (received, total) {
              // Throttle rebuilds to roughly every 1% of the file.
              if (received - lastReported < total ~/ 100 && received != total) return;
              lastReported = received;
              _put(
                key,
                DownloadTask(received: received, total: total, status: DownloadStatus.downloading),
              );
            },
          );
      _remove(key);
      await ref.read(installedModelsControllerProvider.notifier).refresh();
    } on DownloadCancelledException {
      _remove(key);
    } on Object catch (e, stack) {
      reportError(e, stack, context: 'while downloading ${model.id} ($quality)');
      _put(
        key,
        DownloadTask(
          received: 0,
          total: file.size,
          status: DownloadStatus.failed,
          failure: AppFailure.from(e),
        ),
      );
    } finally {
      _signals.remove(key);
    }
  }

  void cancel(LanguageSelection key) => _signals[key]?.cancel();

  void dismiss(LanguageSelection key) => _remove(key);

  void _put(LanguageSelection key, DownloadTask task) => state = {...state, key: task};

  void _remove(LanguageSelection key) => state = {...state}..remove(key);
}
