// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LibrarySearch)
final librarySearchProvider = LibrarySearchProvider._();

final class LibrarySearchProvider extends $NotifierProvider<LibrarySearch, String> {
  LibrarySearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'librarySearchProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$librarySearchHash();

  @$internal
  @override
  LibrarySearch create() => LibrarySearch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String>(value));
  }
}

String _$librarySearchHash() => r'd252b787e6866ab72464f7fa09e85c79ad309087';

abstract class _$LibrarySearch extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<String, String>, String, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(documentSummaries)
final documentSummariesProvider = DocumentSummariesProvider._();

final class DocumentSummariesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DocumentSummary>>,
          List<DocumentSummary>,
          Stream<List<DocumentSummary>>
        >
    with $FutureModifier<List<DocumentSummary>>, $StreamProvider<List<DocumentSummary>> {
  DocumentSummariesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'documentSummariesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$documentSummariesHash();

  @$internal
  @override
  $StreamProviderElement<List<DocumentSummary>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<DocumentSummary>> create(Ref ref) {
    return documentSummaries(ref);
  }
}

String _$documentSummariesHash() => r'e4b58f31071812ee0f8091755a0d8bccf01e5577';
