import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paging_tuning.dart';
import 'package:sewlect/features/admin/data/mappers/catalog_audit_mapper.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_audit_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiAdminAuditRepository implements AdminAuditRepository {
  new({required this._client});

  final AdminCatalogAuditClient _client;

  @override
  Future<Paged<CatalogAudit>> list({
    AuditReviewStatus status = AuditReviewStatus.open,
    AuditVerdict? verdict,
    AuditRole? role,
    int page = 0,
    int? size,
  }) async => (await guardApiCall(
    () => _client.list2(
      status: List2Status.fromJson(status.wire),
      verdict: verdict == null ? null : List2Verdict.fromJson(verdict.wire),
      role: role == null ? null : List2Role.fromJson(role.wire),
      page: page,
      size: size ?? PagingTuning.pageSize,
    ),
  )).toDomain();

  @override
  Future<List<VocabularyValue>> vocabulary(AuditAttribute attribute) async =>
      (await guardApiCall(
        () => _client.vocabulary(
          attribute: VocabularyAttribute.fromJson(attribute.wire),
        ),
      )).toDomain();

  @override
  Future<CatalogAudit> apply(
    String auditId,
    Map<AuditAttribute, String> changes,
  ) async => (await guardApiCall(
    () => _client.apply(
      id: auditId,
      body: ApplyAuditRequest(
        changes: {
          for (final entry in changes.entries) entry.key.wire: entry.value,
        },
      ),
    ),
  )).toDomain();

  @override
  Future<CatalogAudit> retire(String auditId) async =>
      (await guardApiCall(() => _client.retire(id: auditId))).toDomain();

  @override
  Future<CatalogAudit> dismiss(String auditId) async =>
      (await guardApiCall(() => _client.dismiss(id: auditId))).toDomain();

  @override
  Future<CatalogAudit> revert(String auditId) async =>
      (await guardApiCall(() => _client.revert(id: auditId))).toDomain();

  @override
  Future<CatalogAudit> reopen(String auditId) async =>
      (await guardApiCall(() => _client.reopen(id: auditId))).toDomain();

  @override
  Future<BulkRetirePreview> bulkRetirePreview(double maxScore) async =>
      (await guardApiCall(() => _client.bulkRetirePreview(maxScore: maxScore)))
          .toDomain();

  @override
  Future<BulkPreview> bulkPreview(double minConfidence) async =>
      (await guardApiCall(
        () => _client.bulkPreview(minConfidence: minConfidence),
      )).toDomain();
}
