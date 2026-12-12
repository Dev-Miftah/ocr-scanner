// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_source_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pageSourceStore)
final pageSourceStoreProvider = PageSourceStoreProvider._();

final class PageSourceStoreProvider
    extends $FunctionalProvider<PageSourceStore, PageSourceStore, PageSourceStore>
    with $Provider<PageSourceStore> {
  PageSourceStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pageSourceStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pageSourceStoreHash();

  @$internal
  @override
  $ProviderElement<PageSourceStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PageSourceStore create(Ref ref) {
    return pageSourceStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PageSourceStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PageSourceStore>(value),
    );
  }
}

String _$pageSourceStoreHash() => r'c4545d1727cce6d376fab272f36fba66dca65b74';
