// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_users_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Users section: accounts found by the start of their email, and the
/// role of each one.

@ProviderFor(AdminUsersController)
final adminUsersControllerProvider = AdminUsersControllerProvider._();

/// The Users section: accounts found by the start of their email, and the
/// role of each one.
final class AdminUsersControllerProvider
    extends $AsyncNotifierProvider<AdminUsersController, AdminUsersState> {
  /// The Users section: accounts found by the start of their email, and the
  /// role of each one.
  AdminUsersControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'adminUsersControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminUsersControllerHash();

  @$internal
  @override
  AdminUsersController create() => AdminUsersController();
}

String _$adminUsersControllerHash() =>
    r'2e206c999ece5ce808c0a93fa3ec24e0822e5a53';

/// The Users section: accounts found by the start of their email, and the
/// role of each one.

abstract class _$AdminUsersController extends $AsyncNotifier<AdminUsersState> {
  FutureOr<AdminUsersState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AdminUsersState>, AdminUsersState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AdminUsersState>, AdminUsersState>,
              AsyncValue<AdminUsersState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
