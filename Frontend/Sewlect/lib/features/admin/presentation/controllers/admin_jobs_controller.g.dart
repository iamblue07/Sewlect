// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_jobs_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One section's full history, newest first. Running jobs keep their progress
/// fresh while the page is visible.

@ProviderFor(AdminJobsController)
final adminJobsControllerProvider = AdminJobsControllerFamily._();

/// One section's full history, newest first. Running jobs keep their progress
/// fresh while the page is visible.
final class AdminJobsControllerProvider
    extends $AsyncNotifierProvider<AdminJobsController, AdminJobsState> {
  /// One section's full history, newest first. Running jobs keep their progress
  /// fresh while the page is visible.
  AdminJobsControllerProvider._({
    required AdminJobsControllerFamily super.from,
    required AdminSection super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'adminJobsControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminJobsControllerHash();

  @override
  String toString() {
    return r'adminJobsControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AdminJobsController create() => AdminJobsController();

  @override
  bool operator ==(Object other) {
    return other is AdminJobsControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminJobsControllerHash() =>
    r'd3128a1d3b0e46f63180b41adcb3472f1e5ce97f';

/// One section's full history, newest first. Running jobs keep their progress
/// fresh while the page is visible.

final class AdminJobsControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          AdminJobsController,
          AsyncValue<AdminJobsState>,
          AdminJobsState,
          FutureOr<AdminJobsState>,
          AdminSection
        > {
  AdminJobsControllerFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'adminJobsControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One section's full history, newest first. Running jobs keep their progress
  /// fresh while the page is visible.

  AdminJobsControllerProvider call(AdminSection section) =>
      AdminJobsControllerProvider._(argument: section, from: this);

  @override
  String toString() => r'adminJobsControllerProvider';
}

/// One section's full history, newest first. Running jobs keep their progress
/// fresh while the page is visible.

abstract class _$AdminJobsController extends $AsyncNotifier<AdminJobsState> {
  late final _$args = ref.$arg as AdminSection;
  AdminSection get section => _$args;

  FutureOr<AdminJobsState> build(AdminSection section);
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
    return element.handleCreate(ref, () => build(_$args));
  }
}
