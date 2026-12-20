import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_check.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/enums/job_unavailable_reason.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/presentation/state/section_status.dart';
import 'package:sewlect/features/admin/presentation/state/start_outcome.dart';
import 'package:sewlect/l10n/app_localizations.dart';

/// Words for the admin console's enums.
extension AdminLabels on AppLocalizations {
  String jobKindLabel(AdminJobKind kind) => switch (kind) {
    AdminJobKind.embedMissing => adminJobEmbedMissing,
    AdminJobKind.reembedAll => adminJobReembedAll,
    AdminJobKind.catalogAudit => adminJobCatalogAudit,
    AdminJobKind.auditBulkApply => adminJobBulkApply,
    AdminJobKind.auditBulkRetire => adminJobBulkRetire,
    AdminJobKind.auditPinRepair => adminJobPinRepair,
    AdminJobKind.wearProfile => adminJobWearProfile,
    AdminJobKind.clearOutfitCache => adminJobClearCache,
    AdminJobKind.dropRetiredFeedEntries => adminJobDropRetired,
    AdminJobKind.outfitRescore => adminJobRescore,
    AdminJobKind.unknown => adminJobUnknown,
  };

  String jobStatusLabel(AdminJobStatus status) => switch (status) {
    AdminJobStatus.queued => adminStatusQueued,
    AdminJobStatus.running => adminStatusRunning,
    AdminJobStatus.cancelling => adminStatusCancelling,
    AdminJobStatus.succeeded => adminStatusSucceeded,
    AdminJobStatus.failed => adminStatusFailed,
    AdminJobStatus.cancelled => adminStatusCancelled,
    AdminJobStatus.interrupted => adminStatusInterrupted,
    AdminJobStatus.unknown => adminStatusUnknown,
  };

  String verdictLabel(AuditVerdict verdict) => switch (verdict) {
    AuditVerdict.retire => adminVerdictRetire,
    AuditVerdict.fix => adminVerdictFix,
    AuditVerdict.review => adminVerdictReview,
    AuditVerdict.ok => adminVerdictOk,
    AuditVerdict.unknown => adminJobUnknown,
  };

  String checkLabel(AuditCheck check) => switch (check) {
    AuditCheck.singleItem => adminCheckSingleItem,
    AuditCheck.name => adminCheckName,
    AuditCheck.gender => adminCheckGender,
    AuditCheck.articleType => adminCheckArticleType,
    AuditCheck.baseColour => adminCheckBaseColour,
    AuditCheck.usage => adminCheckUsage,
  };

  String attributeLabel(AuditAttribute attribute) =>
      checkLabel(attribute.check);

  String roleLabel(AuditRole role) => switch (role) {
    AuditRole.top => outfitRoleTop,
    AuditRole.bottom => outfitRoleBottom,
    AuditRole.fullBody => outfitRoleFullBody,
    AuditRole.footwear => outfitRoleFootwear,
    AuditRole.outerwear => outfitRoleOuterwear,
    AuditRole.accessory => outfitRoleAccessory,
  };

  String modelRoleLabel(ModelRole role) => switch (role) {
    ModelRole.chat => adminModelChat,
    ModelRole.classifier => adminModelClassifier,
    ModelRole.embedding => adminModelEmbedding,
    ModelRole.embeddingShadow => adminShadowHeading,
  };

  String reviewStatusLabel(AuditReviewStatus status) => switch (status) {
    AuditReviewStatus.applied => adminAuditStatusApplied,
    AuditReviewStatus.retired => adminAuditStatusRetired,
    AuditReviewStatus.dismissed => adminAuditStatusDismissed,
    AuditReviewStatus.open ||
    AuditReviewStatus.superseded ||
    AuditReviewStatus.unknown => adminAuditStatusOpen,
  };

  /// A failure in the console's own words: which job is in the way for a
  /// conflict, and that a busy server is only a moment's wait.
  String adminFailureText(AppFailure failure, {AdminJob? inTheWay}) =>
      switch (failure) {
        ConflictFailure() =>
          inTheWay == null
              ? adminConflict
              : adminConflictNamed(jobKindLabel(inTheWay.kind)),
        UnavailableFailure(:final message) => message ?? adminUnavailable,
        _ => failure.userMessage(this),
      };

  /// Why a start did not go through, or null when the job started.
  String? startOutcomeText(StartOutcome outcome) => switch (outcome) {
    JobStarted() => null,
    JobConflict(:final inTheWay) => adminFailureText(
      const ConflictFailure(),
      inTheWay: inTheWay,
    ),
    JobTypeUnavailable() => adminUnavailable,
    JobStartFailed(:final failure) => adminFailureText(failure),
  };

  String sectionName(AdminSection section) => switch (section) {
    AdminSection.embeddings => adminSectionEmbeddings,
    AdminSection.audit => adminSectionAudit,
    AdminSection.outfitFacts => adminSectionOutfitFacts,
    AdminSection.feed => adminSectionFeed,
    AdminSection.stylist => adminSectionStylist,
    AdminSection.users => adminSectionUsers,
  };

  String sectionChip(AdminSection section) => switch (section) {
    AdminSection.embeddings => adminSectionEmbeddings,
    AdminSection.audit => adminChipAudit,
    AdminSection.outfitFacts => adminSectionOutfitFacts,
    AdminSection.feed => adminChipFeed,
    AdminSection.stylist => adminChipStylist,
    AdminSection.users => adminSectionUsers,
  };

  String sectionStatusLabel(SectionStatus status) => switch (status) {
    SectionRunning(:final progress) => adminSectionRunning(
      (progress * 100).floor(),
    ),
    SectionUnavailable() => adminSectionUnavailable,
    SectionNeedsAttention() => adminSectionAttention,
    SectionIdle() => adminSectionIdle,
  };

  String unavailableReason(JobUnavailableReason? reason) => switch (reason) {
    JobUnavailableReason.providerNotConfigured => adminUnavailableProvider,
    JobUnavailableReason.unknown || null => adminUnavailableOther,
  };

  String jobActionLabel(AdminJobKind kind) => switch (kind) {
    AdminJobKind.embedMissing => adminStartEmbedMissing,
    AdminJobKind.reembedAll => adminStartReembedAll,
    AdminJobKind.catalogAudit => adminStartAudit,
    AdminJobKind.auditBulkApply => adminStartBulkApply,
    AdminJobKind.auditBulkRetire => adminJobBulkRetire,
    AdminJobKind.auditPinRepair => adminJobPinRepair,
    AdminJobKind.wearProfile => adminActionWearProfile,
    AdminJobKind.clearOutfitCache => adminActionClearCache,
    AdminJobKind.dropRetiredFeedEntries => adminActionDropRetired,
    AdminJobKind.outfitRescore => adminActionRescore,
    AdminJobKind.unknown => adminJobUnknown,
  };
}
