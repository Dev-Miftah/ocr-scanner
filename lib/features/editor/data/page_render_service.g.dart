// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_render_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pageRenderService)
final pageRenderServiceProvider = PageRenderServiceProvider._();

final class PageRenderServiceProvider
    extends $FunctionalProvider<PageRenderService, PageRenderService, PageRenderService>
    with $Provider<PageRenderService> {
  PageRenderServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pageRenderServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pageRenderServiceHash();

  @$internal
  @override
  $ProviderElement<PageRenderService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PageRenderService create(Ref ref) {
    return pageRenderService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PageRenderService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PageRenderService>(value),
    );
  }
}

String _$pageRenderServiceHash() => r'7023e98b070825fef395cd064c9c5e01763a7ea0';

@ProviderFor(pagePreview)
final pagePreviewProvider = PagePreviewFamily._();

final class PagePreviewProvider
    extends $FunctionalProvider<AsyncValue<Uint8List>, Uint8List, FutureOr<Uint8List>>
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  PagePreviewProvider._({
    required PagePreviewFamily super.from,
    required (ScanPage, int) super.argument,
  }) : super(
         retry: null,
         name: r'pagePreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pagePreviewHash();

  @override
  String toString() {
    return r'pagePreviewProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List> create(Ref ref) {
    final argument = this.argument as (ScanPage, int);
    return pagePreview(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PagePreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pagePreviewHash() => r'790435fd26c635d52298e9cf39f8a3665dfa6931';

final class PagePreviewFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List>, (ScanPage, int)> {
  PagePreviewFamily._()
    : super(
        retry: null,
        name: r'pagePreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PagePreviewProvider call(ScanPage page, int maxDimension) =>
      PagePreviewProvider._(argument: (page, maxDimension), from: this);

  @override
  String toString() => r'pagePreviewProvider';
}
