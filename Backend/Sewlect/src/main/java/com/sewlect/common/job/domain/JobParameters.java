package com.sewlect.common.job.domain;

import com.sewlect.common.job.enums.JobParameter;
import org.jspecify.annotations.Nullable;

import java.util.EnumSet;
import java.util.Map;
import java.util.Set;

public record JobParameters(
        @Nullable Integer limit,
        @Nullable String model,
        @Nullable Map<String, Double> thresholds,
        @Nullable Double minConfidence,
        @Nullable Boolean reaudit,
        @Nullable Double maxScore,
        @Nullable Boolean dryRun,
        @Nullable Boolean reprofile
) {

    public static final JobParameters NONE = new JobParameters(null, null, null, null, null, null, null, null);

    public Set<JobParameter> present() {
        Set<JobParameter> present = EnumSet.noneOf(JobParameter.class);
        if (limit != null) {
            present.add(JobParameter.LIMIT);
        }
        if (model != null) {
            present.add(JobParameter.MODEL);
        }
        if (thresholds != null) {
            present.add(JobParameter.THRESHOLDS);
        }
        if (minConfidence != null) {
            present.add(JobParameter.MIN_CONFIDENCE);
        }
        if (reaudit != null) {
            present.add(JobParameter.REAUDIT);
        }
        if (maxScore != null) {
            present.add(JobParameter.MAX_SCORE);
        }
        if (dryRun != null) {
            present.add(JobParameter.DRY_RUN);
        }
        if (reprofile != null) {
            present.add(JobParameter.REPROFILE);
        }
        return present;
    }

    public long limitOr(long fallback) {
        return limit != null ? Math.min(limit, fallback) : fallback;
    }

    public boolean reauditRequested() {
        return Boolean.TRUE.equals(reaudit);
    }

    public boolean dryRunRequested() {
        return Boolean.TRUE.equals(dryRun);
    }

    public boolean reprofileRequested() {
        return Boolean.TRUE.equals(reprofile);
    }
}
