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
public class AuditBulkRetireJobHandler implements JobHandler {

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "AUDIT_BULK_RETIRE";
    // Summary keys are part of the job API: stored results and the admin app read them by name.
    public static final String RETIRED = "retired";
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
        return "admin.job.auditBulkRetire";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of(JobParameter.MAX_SCORE);
    }

    @Override
    public void validate(JobParameters parameters, Map<String, String> fieldErrors) {
        Double maxScore = parameters.maxScore();
        if (maxScore == null) {
            fieldErrors.put(JobParameter.MAX_SCORE.fieldName(), "is required");
        } else if (maxScore < 0 || maxScore > 1) {
            fieldErrors.put(JobParameter.MAX_SCORE.fieldName(), "must be between 0 and 1");
        }
    }

    @Override
    public long total(JobParameters parameters) {
        return reviewService.findBulkRetireCandidates(maxScore(parameters)).size();
    }

    @Override
    public void run(JobContext context) {
        double maxScore = maxScore(context.parameters());
        List<UUID> candidates = reviewService.findBulkRetireCandidates(maxScore);
        runner.forEachItem(context, candidates, UUID::toString, auditId -> {
            boolean retired = reviewService.retireIfStillCandidate(auditId, maxScore, context.startedBy());
            context.incrementSummary(retired ? RETIRED : SKIPPED, 1);
        }, (auditId, failure) -> log.warn("Bulk retire failed for audit {} in job {}: {}", auditId, context.jobId(),
                failure.getMessage()));
    }

    private double maxScore(JobParameters parameters) {
        Double maxScore = parameters.maxScore();
        return maxScore != null ? maxScore : 0.0;
    }
}
