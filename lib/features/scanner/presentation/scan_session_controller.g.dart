// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_session_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ScanSessionController)
final scanSessionControllerProvider = ScanSessionControllerProvider._();

final class ScanSessionControllerProvider
    extends $NotifierProvider<ScanSessionController, ScanSession> {
  ScanSessionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scanSessionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scanSessionControllerHash();

  @$internal
  @override
  ScanSessionController create() => ScanSessionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScanSession value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScanSession>(value),
    );
  }
}

String _$scanSessionControllerHash() => r'1e355a7086e8100180235e70f5f1616b3e07181c';

abstract class _$ScanSessionController extends $Notifier<ScanSession> {
  ScanSession build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ScanSession, ScanSession>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ScanSession, ScanSession>,
              ScanSession,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
