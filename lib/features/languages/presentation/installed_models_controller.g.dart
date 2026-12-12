// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'installed_models_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(InstalledModelsController)
final installedModelsControllerProvider = InstalledModelsControllerProvider._();

final class InstalledModelsControllerProvider
    extends $AsyncNotifierProvider<InstalledModelsController, List<InstalledModel>> {
  InstalledModelsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'installedModelsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$installedModelsControllerHash();

  @$internal
  @override
  InstalledModelsController create() => InstalledModelsController();
}

String _$installedModelsControllerHash() => r'95aefcf0056a1a4c78092beb6733946c9fb65844';

abstract class _$InstalledModelsController extends $AsyncNotifier<List<InstalledModel>> {
  FutureOr<List<InstalledModel>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<InstalledModel>>, List<InstalledModel>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<InstalledModel>>, List<InstalledModel>>,
              AsyncValue<List<InstalledModel>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
