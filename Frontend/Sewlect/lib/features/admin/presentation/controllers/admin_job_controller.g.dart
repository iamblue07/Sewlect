// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_job_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One job: its live progress, and cancelling or resuming it.

@ProviderFor(AdminJobController)
final adminJobControllerProvider = AdminJobControllerFamily._();

/// One job: its live progress, and cancelling or resuming it.
final class AdminJobControllerProvider
    extends $AsyncNotifierProvider<AdminJobController, AdminJobState> {
  /// One job: its live progress, and cancelling or resuming it.
  AdminJobControllerProvider._({
    required AdminJobControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'adminJobControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminJobControllerHash();

  @override
  String toString() {
    return r'adminJobControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AdminJobController create() => AdminJobController();

  @override
  bool operator ==(Object other) {
    return other is AdminJobControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminJobControllerHash() =>
    r'42825c1421123561b555ee34b5b90be7db04ba5a';

/// One job: its live progress, and cancelling or resuming it.

final class AdminJobControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          AdminJobController,
          AsyncValue<AdminJobState>,
          AdminJobState,
          FutureOr<AdminJobState>,
          String
        > {
  AdminJobControllerFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'adminJobControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One job: its live progress, and cancelling or resuming it.

  AdminJobControllerProvider call(String id) =>
      AdminJobControllerProvider._(argument: id, from: this);

  @override
  String toString() => r'adminJobControllerProvider';
}

/// One job: its live progress, and cancelling or resuming it.

abstract class _$AdminJobController extends $AsyncNotifier<AdminJobState> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  FutureOr<AdminJobState> build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AdminJobState>, AdminJobState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AdminJobState>, AdminJobState>,
              AsyncValue<AdminJobState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
