// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quick_ocr_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(QuickOcrController)
final quickOcrControllerProvider = QuickOcrControllerFamily._();

final class QuickOcrControllerProvider
    extends $NotifierProvider<QuickOcrController, QuickOcrState> {
  QuickOcrControllerProvider._({
    required QuickOcrControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'quickOcrControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$quickOcrControllerHash();

  @override
  String toString() {
    return r'quickOcrControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  QuickOcrController create() => QuickOcrController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuickOcrState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuickOcrState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is QuickOcrControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$quickOcrControllerHash() => r'a3ed57528040e7e502992f95d63f18825c78568b';

final class QuickOcrControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          QuickOcrController,
          QuickOcrState,
          QuickOcrState,
          QuickOcrState,
          String
        > {
  QuickOcrControllerFamily._()
    : super(
        retry: null,
        name: r'quickOcrControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  QuickOcrControllerProvider call(String imagePath) =>
      QuickOcrControllerProvider._(argument: imagePath, from: this);

  @override
  String toString() => r'quickOcrControllerProvider';
}

abstract class _$QuickOcrController extends $Notifier<QuickOcrState> {
  late final _$args = ref.$arg as String;
  String get imagePath => _$args;

  QuickOcrState build(String imagePath);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<QuickOcrState, QuickOcrState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<QuickOcrState, QuickOcrState>,
              QuickOcrState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
