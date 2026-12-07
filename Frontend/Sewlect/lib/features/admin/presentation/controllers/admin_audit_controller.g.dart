// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_audit_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The review queue: open audits worst first, or the ones already decided.

@ProviderFor(AdminAuditController)
final adminAuditControllerProvider = AdminAuditControllerProvider._();

/// The review queue: open audits worst first, or the ones already decided.
final class AdminAuditControllerProvider
    extends $AsyncNotifierProvider<AdminAuditController, AuditQueueState> {
  /// The review queue: open audits worst first, or the ones already decided.
  AdminAuditControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'adminAuditControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminAuditControllerHash();

  @$internal
  @override
  AdminAuditController create() => AdminAuditController();
}

String _$adminAuditControllerHash() =>
    r'c620016dfd7b371a93d3c1e0a1e8af3184918742';

/// The review queue: open audits worst first, or the ones already decided.

abstract class _$AdminAuditController extends $AsyncNotifier<AuditQueueState> {
  FutureOr<AuditQueueState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AuditQueueState>, AuditQueueState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AuditQueueState>, AuditQueueState>,
              AsyncValue<AuditQueueState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
