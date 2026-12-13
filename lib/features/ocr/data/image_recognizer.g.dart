// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_recognizer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(imageRecognizer)
final imageRecognizerProvider = ImageRecognizerProvider._();

final class ImageRecognizerProvider
    extends $FunctionalProvider<ImageRecognizer, ImageRecognizer, ImageRecognizer>
    with $Provider<ImageRecognizer> {
  ImageRecognizerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imageRecognizerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imageRecognizerHash();

  @$internal
  @override
  $ProviderElement<ImageRecognizer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ImageRecognizer create(Ref ref) {
    return imageRecognizer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageRecognizer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageRecognizer>(value),
    );
  }
}

String _$imageRecognizerHash() => r'7930adfe54e50ea9df253ff3fc04c5a38f355157';
