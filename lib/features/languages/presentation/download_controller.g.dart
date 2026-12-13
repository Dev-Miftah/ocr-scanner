// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'download_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(modelDownloader)
final modelDownloaderProvider = ModelDownloaderProvider._();

final class ModelDownloaderProvider
    extends $FunctionalProvider<ModelDownloader, ModelDownloader, ModelDownloader>
    with $Provider<ModelDownloader> {
  ModelDownloaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'modelDownloaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$modelDownloaderHash();

  @$internal
  @override
  $ProviderElement<ModelDownloader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ModelDownloader create(Ref ref) {
    return modelDownloader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ModelDownloader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ModelDownloader>(value),
    );
  }
}

String _$modelDownloaderHash() => r'854b933b741f4c170bfb155f9b19c7dce6170d38';

@ProviderFor(DownloadController)
final downloadControllerProvider = DownloadControllerProvider._();

final class DownloadControllerProvider
    extends $NotifierProvider<DownloadController, Map<LanguageSelection, DownloadTask>> {
  DownloadControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadControllerHash();

  @$internal
  @override
  DownloadController create() => DownloadController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<LanguageSelection, DownloadTask> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<LanguageSelection, DownloadTask>>(value),
    );
  }
}

String _$downloadControllerHash() => r'a8a1843a170e657f64838534f8a8b5e9583d363d';

abstract class _$DownloadController extends $Notifier<Map<LanguageSelection, DownloadTask>> {
  Map<LanguageSelection, DownloadTask> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<Map<LanguageSelection, DownloadTask>, Map<LanguageSelection, DownloadTask>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Map<LanguageSelection, DownloadTask>,
                Map<LanguageSelection, DownloadTask>
              >,
              Map<LanguageSelection, DownloadTask>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
