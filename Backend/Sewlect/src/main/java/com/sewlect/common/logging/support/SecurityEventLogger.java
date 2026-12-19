package com.sewlect.common.logging.support;

import org.jspecify.annotations.Nullable;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

@Component
public class SecurityEventLogger {

    public static final String AUDIT_LOGGER_NAME = "com.sewlect.security.audit";

    private static final Logger log = LoggerFactory.getLogger(AUDIT_LOGGER_NAME);

    public void registrationSucceeded(UUID userId) {
        log.info("event=registration outcome=success userId={}", userId);
    }

    public void loginSucceeded(UUID userId) {
        log.info("event=login outcome=success userId={}", userId);
    }

    public void loginFailed() {
        log.warn("event=login outcome=failure");
    }

    public void logoutSucceeded(UUID userId) {
        log.info("event=logout outcome=success userId={}", userId);
    }

    public void refreshTokenRotated(UUID userId) {
        log.info("event=token_rotation outcome=success userId={}", userId);
    }

    public void passwordChanged(UUID userId, int deletedTokenCount) {
        log.info("event=password_change outcome=success userId={} deletedTokens={}", userId, deletedTokenCount);
    }

    public void passwordChangeRejected(UUID userId) {
        log.warn("event=password_change outcome=failure userId={}", userId);
    }

    public void accountDeleted(UUID userId) {
        log.info("event=account_deletion outcome=success userId={}", userId);
    }

    public void refreshTokenReuseDetected(UUID userId, int revokedTokenCount) {
        log.warn("event=token_reuse_detected outcome=all_tokens_revoked userId={} revokedTokens={}",
                userId, revokedTokenCount);
    }

    public void stylistMessageBlocked(UUID userId, List<String> categories) {
        log.warn("event=stylist_message_blocked userId={} categories={}", userId, String.join(",", categories));
    }

    public void promptSearchFlagged(UUID userId, String reason, List<String> categories) {
        log.warn("event=prompt_search_flagged userId={} reason={} categories={}", userId, reason,
                String.join(",", categories));
    }

    public void stylistStrikeRecorded(UUID userId, String reason) {
        log.warn("event=stylist_strike userId={} reason={}", userId, reason);
    }

    public void stylistPaused(UUID userId, Duration duration) {
        log.warn("event=stylist_paused userId={} durationMinutes={}", userId, duration.toMinutes());
    }

    public void adminJobStarted(UUID adminId, UUID jobId, String type) {
        log.info("event=admin_job_started adminId={} jobId={} type={}", adminId, jobId, type);
    }

    public void adminJobCancelled(UUID adminId, UUID jobId) {
        log.info("event=admin_job_cancelled adminId={} jobId={}", adminId, jobId);
    }

    public void adminJobResumed(UUID adminId, UUID jobId) {
        log.info("event=admin_job_resumed adminId={} jobId={}", adminId, jobId);
    }

    public void aiModelChanged(UUID adminId, String role, String model) {
        log.info("event=ai_model_changed adminId={} role={} model={}", adminId, role, model);
    }

    public void embeddingModelActivated(UUID adminId, String model) {
        log.info("event=embedding_model_activated adminId={} model={}", adminId, model);
    }

    public void embeddingModelRolledBack(UUID adminId, String model) {
        log.info("event=embedding_model_rolled_back adminId={} model={}", adminId, model);
    }

    public void embeddingShadowDiscarded(UUID adminId) {
        log.info("event=embedding_shadow_discarded adminId={}", adminId);
    }

    public void productRetired(@Nullable UUID adminId, UUID productId) {
        log.info("event=product_retired adminId={} productId={}", adminId, productId);
    }

    public void productRestored(UUID adminId, UUID productId) {
        log.info("event=product_restored adminId={} productId={}", adminId, productId);
    }

    public void catalogAuditApplied(UUID adminId, UUID auditId, UUID productId) {
        log.info("event=catalog_audit_applied adminId={} auditId={} productId={}", adminId, auditId, productId);
    }

    public void catalogAuditReverted(UUID adminId, UUID auditId, UUID productId) {
        log.info("event=catalog_audit_reverted adminId={} auditId={} productId={}", adminId, auditId, productId);
    }

    public void catalogAuditDismissed(UUID adminId, UUID auditId) {
        log.info("event=catalog_audit_dismissed adminId={} auditId={}", adminId, auditId);
    }

    public void catalogAuditReopened(UUID adminId, UUID auditId) {
        log.info("event=catalog_audit_reopened adminId={} auditId={}", adminId, auditId);
    }

    public void userRoleChanged(UUID adminId, UUID userId, String previousRole, String newRole) {
        log.info("event=user_role_changed adminId={} userId={} previousRole={} newRole={}", adminId, userId,
                previousRole, newRole);
    }

    public void wearProfileEdited(UUID adminId, UUID productId, String changes) {
        log.info("event=wear_profile_edited adminId={} productId={} changes={}", adminId, productId, changes);
    }
}
