// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_audit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogAuditResponse _$CatalogAuditResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'auditId',
      'product',
      'classifierModel',
      'verdict',
      'reviewStatus',
      'score',
      'scores',
      'thresholds',
      'suggestions',
      'appliedChanges',
      'createdAt',
    ],
    disallowNullValues: const [
      'auditId',
      'product',
      'classifierModel',
      'verdict',
      'reviewStatus',
      'score',
      'scores',
      'thresholds',
      'suggestions',
      'appliedChanges',
      'createdAt',
    ],
  );
  return CatalogAuditResponse(
    auditId: json['auditId'] as String,
    jobId: json['jobId'] as String?,
    product: AuditProductSnapshot.fromJson(
      json['product'] as Map<String, dynamic>,
    ),
    classifierModel: json['classifierModel'] as String,
    verdict: CatalogAuditResponse._read_verdict(json['verdict']),
    reviewStatus: CatalogAuditResponse._read_reviewStatus(json['reviewStatus']),
    score: json['score'] as num,
    scores: Map<String, num>.from(json['scores'] as Map),
    thresholds: Map<String, num>.from(json['thresholds'] as Map),
    suggestions: (json['suggestions'] as List<dynamic>)
        .map((e) => AuditSuggestionResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    appliedChanges: (json['appliedChanges'] as List<dynamic>)
        .map((e) => FieldChangeResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    reviewedAt: CatalogAuditResponse._read_reviewedAt(json['reviewedAt']),
    createdAt: CatalogAuditResponse._read_createdAt(json['createdAt']),
    additionalProperties:
        CatalogAuditResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogAuditResponse._readExtras(
            CatalogAuditResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogAuditResponseToJson(
  CatalogAuditResponse instance,
) => <String, dynamic>{
  'auditId': instance.auditId,
  'jobId': ?instance.jobId,
  'product': instance.product.toJson(),
  'classifierModel': instance.classifierModel,
  'verdict': ?CatalogAuditResponse._write_verdict(instance.verdict),
  'reviewStatus': ?CatalogAuditResponse._write_reviewStatus(
    instance.reviewStatus,
  ),
  'score': instance.score,
  'scores': instance.scores,
  'thresholds': instance.thresholds,
  'suggestions': instance.suggestions.map((e) => e.toJson()).toList(),
  'appliedChanges': instance.appliedChanges.map((e) => e.toJson()).toList(),
  'reviewedAt': ?CatalogAuditResponse._write_reviewedAt(instance.reviewedAt),
  'createdAt': ?CatalogAuditResponse._write_createdAt(instance.createdAt),
};
