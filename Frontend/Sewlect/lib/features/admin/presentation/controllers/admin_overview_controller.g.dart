// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The admin Overview. It follows the running jobs while the page is visible.

@ProviderFor(AdminOverviewController)
final adminOverviewControllerProvider = AdminOverviewControllerProvider._();

/// The admin Overview. It follows the running jobs while the page is visible.
final class AdminOverviewControllerProvider
    extends $AsyncNotifierProvider<AdminOverviewController, AdminOverview> {
  /// The admin Overview. It follows the running jobs while the page is visible.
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
    r'2ed0db482e3a4db0b804c4a2f7da753eb57ea4c7';

/// The admin Overview. It follows the running jobs while the page is visible.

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
