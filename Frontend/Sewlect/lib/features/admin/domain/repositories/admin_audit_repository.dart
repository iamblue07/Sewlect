import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';

abstract interface class AdminAuditRepository {
  /// No [size] means the usual page size.
  Future<Paged<CatalogAudit>> list({
    AuditReviewStatus status = AuditReviewStatus.open,
    AuditVerdict? verdict,
    AuditRole? role,
    int page = 0,
    int? size,
  });

  Future<List<VocabularyValue>> vocabulary(AuditAttribute attribute);

  Future<CatalogAudit> apply(
    String auditId,
    Map<AuditAttribute, String> changes,
  );

  Future<CatalogAudit> retire(String auditId);

  Future<CatalogAudit> dismiss(String auditId);

  /// Undoes an apply.
  Future<CatalogAudit> revert(String auditId);

  /// Undoes a retire or a dismiss.
  Future<CatalogAudit> reopen(String auditId);

  Future<BulkPreview> bulkPreview(double minConfidence);

  Future<BulkRetirePreview> bulkRetirePreview(double maxScore);
}
