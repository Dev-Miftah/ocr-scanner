// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DocumentController)
final documentControllerProvider = DocumentControllerFamily._();

final class DocumentControllerProvider
    extends $AsyncNotifierProvider<DocumentController, DocumentViewState> {
  DocumentControllerProvider._({
    required DocumentControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'documentControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$documentControllerHash();

  @override
  String toString() {
    return r'documentControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DocumentController create() => DocumentController();

  @override
  bool operator ==(Object other) {
    return other is DocumentControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$documentControllerHash() => r'b5d34edc27263de04164602f4e56c82d2be52ca5';

final class DocumentControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          DocumentController,
          AsyncValue<DocumentViewState>,
          DocumentViewState,
          FutureOr<DocumentViewState>,
          String
        > {
  DocumentControllerFamily._()
    : super(
        retry: null,
        name: r'documentControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DocumentControllerProvider call(String documentId) =>
      DocumentControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'documentControllerProvider';
}

abstract class _$DocumentController extends $AsyncNotifier<DocumentViewState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  FutureOr<DocumentViewState> build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<DocumentViewState>, DocumentViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<DocumentViewState>, DocumentViewState>,
              AsyncValue<DocumentViewState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
