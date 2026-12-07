// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_job_starter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The kinds of job the server can start.

@ProviderFor(adminJobTypes)
final adminJobTypesProvider = AdminJobTypesProvider._();

/// The kinds of job the server can start.

final class AdminJobTypesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<JobTypeInfo>>,
          List<JobTypeInfo>,
          FutureOr<List<JobTypeInfo>>
        >
    with
        $FutureModifier<List<JobTypeInfo>>,
        $FutureProvider<List<JobTypeInfo>> {
  /// The kinds of job the server can start.
  AdminJobTypesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminJobTypesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminJobTypesHash();

  @$internal
  @override
  $FutureProviderElement<List<JobTypeInfo>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<JobTypeInfo>> create(Ref ref) {
    return adminJobTypes(ref);
  }
}

String _$adminJobTypesHash() => r'10bbc5f1e52d7dc3e43b0d1f5d3d04a182c72ab2';

/// Starts jobs. The state is true while a start is in flight.

@ProviderFor(AdminJobStarter)
final adminJobStarterProvider = AdminJobStarterProvider._();

/// Starts jobs. The state is true while a start is in flight.
final class AdminJobStarterProvider
    extends $NotifierProvider<AdminJobStarter, bool> {
  /// Starts jobs. The state is true while a start is in flight.
  AdminJobStarterProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'adminJobStarterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminJobStarterHash();

  @$internal
  @override
  AdminJobStarter create() => AdminJobStarter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$adminJobStarterHash() => r'dc441a0d3c2ac4039f162ba2fcc621b529d74491';

/// Starts jobs. The state is true while a start is in flight.

abstract class _$AdminJobStarter extends $Notifier<bool> {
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
