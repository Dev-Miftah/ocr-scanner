// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bundled_models_installer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bundledModels)
final bundledModelsProvider = BundledModelsProvider._();

final class BundledModelsProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  BundledModelsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bundledModelsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bundledModelsHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return bundledModels(ref);
  }
}

String _$bundledModelsHash() => r'0cacfb481b0036c9c66d1ccd03869f18755efafc';
