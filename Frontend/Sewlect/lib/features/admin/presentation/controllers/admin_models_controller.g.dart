// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_models_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which models are live, and the embedding model being swapped in.

@ProviderFor(AdminModelsController)
final adminModelsControllerProvider = AdminModelsControllerProvider._();

/// Which models are live, and the embedding model being swapped in.
final class AdminModelsControllerProvider
    extends $AsyncNotifierProvider<AdminModelsController, AdminModelsState> {
  /// Which models are live, and the embedding model being swapped in.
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
}

String _$adminModelsControllerHash() =>
    r'ff12ba937ced46f996cbb25fa884f81096578407';

/// Which models are live, and the embedding model being swapped in.

abstract class _$AdminModelsController
    extends $AsyncNotifier<AdminModelsState> {
  FutureOr<AdminModelsState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<AdminModelsState>, AdminModelsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AdminModelsState>, AdminModelsState>,
              AsyncValue<AdminModelsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
