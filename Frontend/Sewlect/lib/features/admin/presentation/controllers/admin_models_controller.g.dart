// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_models_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Changes the live models. The state is true while a change is in flight.

@ProviderFor(AdminModelsController)
final adminModelsControllerProvider = AdminModelsControllerProvider._();

/// Changes the live models. The state is true while a change is in flight.
final class AdminModelsControllerProvider
    extends $NotifierProvider<AdminModelsController, bool> {
  /// Changes the live models. The state is true while a change is in flight.
  AdminModelsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'adminModelsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminModelsControllerHash();

  @$internal
  @override
  AdminModelsController create() => AdminModelsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$adminModelsControllerHash() =>
    r'f0566a3009dbe805c2a99cebf1b95f1c30f6983d';

/// Changes the live models. The state is true while a change is in flight.

abstract class _$AdminModelsController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
