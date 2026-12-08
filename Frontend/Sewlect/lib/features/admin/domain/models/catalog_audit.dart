import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_check.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';

part 'catalog_audit.freezed.dart';

/// The product as it was when it was audited. Audits carry their own snapshot
/// so the admin feature never depends on the catalog.
@freezed
abstract class AuditProduct with _$AuditProduct {
  const factory({
    required String productId,
    required bool retired,
    String? name,
    Uri? imageUrl,
    String? description,
    double? basePrice,
    String? currency,
    AuditRole? role,
    String? gender,
    String? articleType,
    String? baseColour,
    String? usage,
    DateTime? auditedAt,
  }) = _AuditProduct;

  const new _();

  String? valueOf(AuditAttribute attribute) => switch (attribute) {
    AuditAttribute.gender => gender,
    AuditAttribute.articleType => articleType,
    AuditAttribute.baseColour => baseColour,
    AuditAttribute.usage => usage,
  };
}

@freezed
abstract class RankedOption with _$RankedOption {
  const factory({required String value, required double probability}) =
      _RankedOption;
}

@freezed
abstract class AuditSuggestion with _$AuditSuggestion {
  const factory({
    required AuditAttribute attribute,
    required String suggested,
    required double confidence,
    required bool differsFromCurrent,
    required List<RankedOption> top,
    String? current,
    double? currentProbability,
  }) = _AuditSuggestion;
}

@freezed
abstract class AuditChange with _$AuditChange {
  const factory({
    required String field,
    String? before,
    String? after,
    @Default(false) bool byHand,
  }) = _AuditChange;
}

@freezed
abstract class CatalogAudit with _$CatalogAudit {
  const factory({
    required String auditId,
    required AuditProduct product,
    required String classifierModel,
    required AuditVerdict verdict,
    required AuditReviewStatus reviewStatus,
    required double score,
    required Map<AuditCheck, double> scores,
    required Map<AuditCheck, double> thresholds,
    required List<AuditSuggestion> suggestions,
    required List<AuditChange> appliedChanges,
    required DateTime createdAt,
    String? jobId,
    DateTime? reviewedAt,
  }) = _CatalogAudit;

  const new _();

  bool get open => reviewStatus == AuditReviewStatus.open;

  /// Checks that scored below their threshold.
  List<AuditCheck> get lowChecks => [
    for (final entry in scores.entries)
      if (entry.value < (thresholds[entry.key] ?? 0.5)) entry.key,
  ];

  /// What an audit with no fix to offer is flagged for.
  bool get notOneItem => lowChecks.contains(AuditCheck.singleItem);

  bool get nameDoesNotMatch => lowChecks.contains(AuditCheck.name);

  /// The attributes a card has a row for: those under their threshold and
  /// those the judge looked at again.
  List<AuditAttribute> get flaggedAttributes => [
    for (final attribute in AuditAttribute.values)
      if (lowChecks.contains(attribute.check) ||
          suggestionFor(attribute) != null)
        attribute,
  ];

  AuditSuggestion? suggestionFor(AuditAttribute attribute) {
    for (final suggestion in suggestions) {
      if (suggestion.attribute == attribute) {
        return suggestion;
      }
    }
    return null;
  }

  String? currentValueOf(AuditAttribute attribute) =>
      suggestionFor(attribute)?.current ?? product.valueOf(attribute);

  /// The judge's value, when it differs from the current one.
  String? proposedFor(AuditAttribute attribute) {
    final suggestion = suggestionFor(attribute);
    return suggestion != null && suggestion.differsFromCurrent
        ? suggestion.suggested
        : null;
  }

  /// Only the suggestions that would change something.
  List<AuditSuggestion> get changes => [
    for (final suggestion in suggestions)
      if (suggestion.differsFromCurrent) suggestion,
  ];
}

@freezed
abstract class AuditPage with _$AuditPage {
  const factory({
    required List<CatalogAudit> items,
    required int page,
    required int totalPages,
    required int totalElements,
  }) = _AuditPage;

  const new _();

  bool get hasMore => page + 1 < totalPages;
}

@freezed
abstract class VocabularyValue with _$VocabularyValue {
  const factory({required String value, required int frequency}) =
      _VocabularyValue;
}

@freezed
abstract class BulkRetirePreview with _$BulkRetirePreview {
  const factory({required double maxScore, required int audits}) =
      _BulkRetirePreview;
}

@freezed
abstract class BulkPreview with _$BulkPreview {
  const factory({
    required double minConfidence,
    required int audits,
    required int changes,
  }) = _BulkPreview;
}
