// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LibraryFilter)
final libraryFilterProvider = LibraryFilterProvider._();

final class LibraryFilterProvider extends $NotifierProvider<LibraryFilter, HistoryFilter> {
  LibraryFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryFilterHash();

  @$internal
  @override
  LibraryFilter create() => LibraryFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HistoryFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HistoryFilter>(value),
    );
  }
}

String _$libraryFilterHash() => r'389fc67ca5d201d204b51687dd2cd5957124ed78';

abstract class _$LibraryFilter extends $Notifier<HistoryFilter> {
  HistoryFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HistoryFilter, HistoryFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HistoryFilter, HistoryFilter>,
              HistoryFilter,
              Object?,
              Object?
            >;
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

String _$documentSummariesHash() => r'c0616dd3e8864e024c22d7584a4b803d4e7f35ea';
