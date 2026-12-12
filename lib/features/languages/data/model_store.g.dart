// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(modelStore)
final modelStoreProvider = ModelStoreProvider._();

final class ModelStoreProvider extends $FunctionalProvider<ModelStore, ModelStore, ModelStore>
    with $Provider<ModelStore> {
  ModelStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'modelStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$modelStoreHash();

  @$internal
  @override
  $ProviderElement<ModelStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ModelStore create(Ref ref) {
    return modelStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ModelStore value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<ModelStore>(value));
  }
}

String _$modelStoreHash() => r'36f7fc0c638449ccaa40d173676f8328a73981f6';
