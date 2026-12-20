package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.service.CatalogAuditReviewService;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.common.job.support.ChunkedJobRunner;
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

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "AUDIT_BULK_APPLY";
    // Summary keys are part of the job API: stored results and the admin app read them by name.
    public static final String APPLIED = "applied";
    public static final String SKIPPED = "skipped";

    private final CatalogAuditReviewService reviewService;
    private final ChunkedJobRunner runner;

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
        runner.forEachItem(context, candidates, UUID::toString, auditId -> {
            boolean applied = reviewService.applySuggested(auditId, minConfidence, context.startedBy());
            context.incrementSummary(applied ? APPLIED : SKIPPED, 1);
        }, (auditId, failure) -> log.warn("Bulk apply failed for audit {} in job {}: {}", auditId, context.jobId(),
                failure.getMessage()));
    }

    private double minConfidence(JobParameters parameters) {
        Double minConfidence = parameters.minConfidence();
        return minConfidence != null ? minConfidence : 1.0;
    }
}
