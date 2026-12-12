// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'language_catalog_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(languageCatalog)
final languageCatalogProvider = LanguageCatalogProvider._();

final class LanguageCatalogProvider
    extends
        $FunctionalProvider<AsyncValue<LanguageCatalog>, LanguageCatalog, FutureOr<LanguageCatalog>>
    with $FutureModifier<LanguageCatalog>, $FutureProvider<LanguageCatalog> {
  LanguageCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'languageCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$languageCatalogHash();

  @$internal
  @override
  $FutureProviderElement<LanguageCatalog> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<LanguageCatalog> create(Ref ref) {
    return languageCatalog(ref);
  }
}

String _$languageCatalogHash() => r'022c3cbcf87b23c71489f90e80e6e10c900b0dee';
