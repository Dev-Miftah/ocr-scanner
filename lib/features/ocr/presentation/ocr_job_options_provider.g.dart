// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ocr_job_options_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(defaultOcrJobOptions)
final defaultOcrJobOptionsProvider = DefaultOcrJobOptionsProvider._();

final class DefaultOcrJobOptionsProvider
    extends $FunctionalProvider<AsyncValue<OcrJobOptions>, OcrJobOptions, FutureOr<OcrJobOptions>>
    with $FutureModifier<OcrJobOptions>, $FutureProvider<OcrJobOptions> {
  DefaultOcrJobOptionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'defaultOcrJobOptionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$defaultOcrJobOptionsHash();

  @$internal
  @override
  $FutureProviderElement<OcrJobOptions> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<OcrJobOptions> create(Ref ref) {
    return defaultOcrJobOptions(ref);
  }
}

String _$defaultOcrJobOptionsHash() => r'4a2d1fcfce901368d7f701c36f7e31f9b2d19272';
