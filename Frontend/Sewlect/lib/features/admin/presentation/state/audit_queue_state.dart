import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';

part 'audit_queue_state.freezed.dart';

/// What the admin has done to a card before deciding: which suggested changes
/// are switched off, and which values were picked instead.
@freezed
abstract class AuditDraft with _$AuditDraft {
  const factory({
    @Default(<AuditAttribute>{}) Set<AuditAttribute> off,
    @Default(<AuditAttribute, String>{}) Map<AuditAttribute, String> edits,
  }) = _AuditDraft;

  const new _();

  bool isOn(AuditAttribute attribute) => !off.contains(attribute);

  /// What an apply would send: the picked values, and the judge's changes
  /// that are still on.
  Map<AuditAttribute, String> changesFor(CatalogAudit audit) => {
    for (final attribute in AuditAttribute.values)
      if (isOn(attribute))
        attribute: ?(edits[attribute] ?? audit.proposedFor(attribute)),
  };
}

@freezed
abstract class AuditQueueState with _$AuditQueueState {
  const factory({
    required List<CatalogAudit> items,
    required int total,
    required int page,
    required bool hasMore,
    @Default(false) bool reviewed,
    AuditVerdict? verdict,
    AuditRole? role,
    @Default(false) bool loadingMore,
    AppFailure? loadMoreFailure,
    @Default(<String, AuditDraft>{}) Map<String, AuditDraft> drafts,
    @Default(<String>{}) Set<String> acting,
  }) = _AuditQueueState;

  const new _();

  AuditDraft draftOf(String auditId) => drafts[auditId] ?? const AuditDraft();

  bool isActing(String auditId) => acting.contains(auditId);
}
