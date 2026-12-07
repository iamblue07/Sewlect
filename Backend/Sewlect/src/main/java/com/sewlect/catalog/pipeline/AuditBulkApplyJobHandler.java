package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.service.CatalogAuditReviewService;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Component
@AllArgsConstructor
public class AuditBulkApplyJobHandler implements JobHandler {

    public static final String TYPE = "AUDIT_BULK_APPLY";
    public static final String APPLIED = "applied";
    public static final String SKIPPED = "skipped";
    private static final int PROGRESS_EVERY = 50;

    private final CatalogAuditReviewService reviewService;

    @Override
    public String type() {
        return TYPE;
    }

    @Override
    public String conflictGroup() {
        return CatalogAuditJobHandler.CONFLICT_GROUP;
    }

    @Override
    public String labelKey() {
        return "admin.job.auditBulkApply";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of(JobParameter.MIN_CONFIDENCE);
    }

    @Override
    public void validate(JobParameters parameters, Map<String, String> fieldErrors) {
        Double minConfidence = parameters.minConfidence();
        if (minConfidence == null) {
            fieldErrors.put(JobParameter.MIN_CONFIDENCE.fieldName(), "is required");
        } else if (minConfidence < 0 || minConfidence > 1) {
            fieldErrors.put(JobParameter.MIN_CONFIDENCE.fieldName(), "must be between 0 and 1");
        }
    }

    @Override
    public long total(JobParameters parameters) {
        return reviewService.findBulkCandidates(minConfidence(parameters)).size();
    }

    @Override
    public void run(JobContext context) {
        double minConfidence = minConfidence(context.parameters());
        List<UUID> candidates = reviewService.findBulkCandidates(minConfidence);
        long processed = 0;
        long failed = 0;
        for (UUID auditId : candidates) {
            if (context.remaining() - processed <= 0 || context.cancelRequested()) {
                break;
            }
            try {
                boolean applied = reviewService.applySuggested(auditId, minConfidence, context.startedBy());
                context.incrementSummary(applied ? APPLIED : SKIPPED, 1);
                processed++;
            } catch (RuntimeException exception) {
                log.warn("Bulk apply failed for audit {} in job {}: {}", auditId, context.jobId(), exception.getMessage());
                context.recordItemError(auditId.toString(), String.valueOf(exception.getMessage()));
                failed++;
            }
            if (processed + failed >= PROGRESS_EVERY) {
                context.reportProgress(processed, failed);
                processed = 0;
                failed = 0;
            }
        }
        context.reportProgress(processed, failed);
    }

    private double minConfidence(JobParameters parameters) {
        Double minConfidence = parameters.minConfidence();
        return minConfidence != null ? minConfidence : 1.0;
    }
}
