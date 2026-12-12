// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_importer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pageImporter)
final pageImporterProvider = PageImporterProvider._();

final class PageImporterProvider
    extends $FunctionalProvider<PageImporter, PageImporter, PageImporter>
    with $Provider<PageImporter> {
  PageImporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pageImporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pageImporterHash();

  @$internal
  @override
  $ProviderElement<PageImporter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PageImporter create(Ref ref) {
    return pageImporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PageImporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PageImporter>(value),
    );
  }
}

String _$pageImporterHash() => r'17cb2bf39385bc0ab64c390533bfe6befed640b9';
