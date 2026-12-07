// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_jobs_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The list of jobs, newest first. Running ones keep their progress fresh while
/// the page is visible.

@ProviderFor(AdminJobsController)
final adminJobsControllerProvider = AdminJobsControllerProvider._();

/// The list of jobs, newest first. Running ones keep their progress fresh while
/// the page is visible.
final class AdminJobsControllerProvider
    extends $AsyncNotifierProvider<AdminJobsController, AdminJobsState> {
  /// The list of jobs, newest first. Running ones keep their progress fresh while
  /// the page is visible.
  AdminJobsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'adminJobsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminJobsControllerHash();

  @$internal
  @override
  AdminJobsController create() => AdminJobsController();
}

String _$adminJobsControllerHash() =>
    r'67c023d292265db4eac5e713e1fcd2f3407d1bdc';

/// The list of jobs, newest first. Running ones keep their progress fresh while
/// the page is visible.

abstract class _$AdminJobsController extends $AsyncNotifier<AdminJobsState> {
  FutureOr<AdminJobsState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AdminJobsState>, AdminJobsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AdminJobsState>, AdminJobsState>,
              AsyncValue<AdminJobsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
