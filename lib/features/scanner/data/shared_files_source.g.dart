// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_files_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sharedFiles)
final sharedFilesProvider = SharedFilesProvider._();

final class SharedFilesProvider
    extends $FunctionalProvider<AsyncValue<List<String>>, List<String>, Stream<List<String>>>
    with $FutureModifier<List<String>>, $StreamProvider<List<String>> {
  SharedFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedFilesHash();

  @$internal
  @override
  $StreamProviderElement<List<String>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<String>> create(Ref ref) {
    return sharedFiles(ref);
  }
}

String _$sharedFilesHash() => r'68e3bdf915499da7b22a389e979e0f378de33e67';
