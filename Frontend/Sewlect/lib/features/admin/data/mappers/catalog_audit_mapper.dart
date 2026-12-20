import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_check.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension CatalogAuditMapper on api.CatalogAuditResponse {
  CatalogAudit toDomain() => CatalogAudit(
    auditId: auditId,
    jobId: jobId,
    product: product.toDomain(),
    classifierModel: classifierModel,
    verdict: AuditVerdict.fromWire(verdict.toJson()),
    reviewStatus: AuditReviewStatus.fromWire(reviewStatus.toJson()),
    score: score.toDouble(),
    scores: _checks(scores),
    thresholds: _checks(thresholds),
    suggestions: [for (final suggestion in suggestions) ?suggestion.toDomain()],
    appliedChanges: [
      for (final change in appliedChanges)
        AuditChange(
          field: change.field.toJson(),
          before: change.before,
          after: change.after,
          byHand: change.source?.toJson() == 'MANUAL',
        ),
    ],
    reviewedAt: reviewedAt?.toUtc(),
    createdAt: createdAt.toUtc(),
  );

  static Map<AuditCheck, double> _checks(Map<String, num> values) => {
    for (final entry in values.entries)
      ?AuditCheck.fromWire(entry.key): entry.value.toDouble(),
  };
}

extension AuditProductMapper on api.AuditProductSnapshot {
  AuditProduct toDomain() => AuditProduct(
    productId: productId,
    retired: retired,
    name: name,
    imageUrl: imageUrl == null ? null : Uri.tryParse(imageUrl!),
    description: description,
    basePrice: basePrice?.toDouble(),
    currency: currency,
    role: AuditRole.fromWire(garmentRole?.toJson()),
    gender: gender,
    articleType: articleType,
    baseColour: baseColour,
    usage: usage,
    auditedAt: auditedAt?.toUtc(),
  );
}

extension AuditSuggestionMapper on api.AuditSuggestionResponse {
  AuditSuggestion? toDomain() {
    final known = AuditAttribute.fromWire(attribute.toJson());
    if (known == null) {
      return null;
    }
    return AuditSuggestion(
      attribute: known,
      current: current,
      suggested: suggested,
      confidence: confidence.toDouble(),
      currentProbability: currentProbability?.toDouble(),
      differsFromCurrent: differsFromCurrent,
      top: [
        for (final option in top)
          RankedOption(
            value: option.value,
            probability: option.probability.toDouble(),
          ),
      ],
    );
  }
}

extension AuditPageMapper on api.CatalogAuditPageResponse {
  Paged<CatalogAudit> toDomain() => Paged.of(
    items: [for (final audit in items) audit.toDomain()],
    page: page,
    totalPages: totalPages,
    totalElements: totalElements,
  );
}

extension VocabularyMapper on api.VocabularyResponse {
  List<VocabularyValue> toDomain() => [
    for (final entry in values)
      VocabularyValue(value: entry.value, frequency: entry.frequency),
  ];
}

extension BulkRetirePreviewMapper on api.BulkRetirePreviewResponse {
  BulkRetirePreview toDomain() =>
      BulkRetirePreview(maxScore: maxScore.toDouble(), audits: audits);
}

extension BulkPreviewMapper on api.BulkApplyPreviewResponse {
  BulkPreview toDomain() => BulkPreview(
    minConfidence: minConfidence.toDouble(),
    audits: audits,
    changes: changes,
  );
}
