// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The console's numbers, models and system health.

@ProviderFor(AdminOverviewController)
final adminOverviewControllerProvider = AdminOverviewControllerProvider._();

/// The console's numbers, models and system health.
final class AdminOverviewControllerProvider
    extends $AsyncNotifierProvider<AdminOverviewController, AdminOverview> {
  /// The console's numbers, models and system health.
  AdminOverviewControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'adminOverviewControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminOverviewControllerHash();

  @$internal
  @override
  AdminOverviewController create() => AdminOverviewController();
}

String _$adminOverviewControllerHash() =>
    r'1de9e3303473da70f91c5eb665c55bd66c76ea95';

/// The console's numbers, models and system health.

abstract class _$AdminOverviewController extends $AsyncNotifier<AdminOverview> {
  FutureOr<AdminOverview> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AdminOverview>, AdminOverview>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AdminOverview>, AdminOverview>,
              AsyncValue<AdminOverview>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
