package com.sewlect.outfit.pipeline;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.common.job.support.ChunkedJobRunner;
import com.sewlect.outfit.support.OutfitViewCache;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.Set;

@Component
@AllArgsConstructor
public class ClearOutfitCacheJobHandler implements JobHandler {

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "CLEAR_OUTFIT_CACHE";
    // Summary keys are part of the job API: stored results and the admin app read them by name.
    public static final String DELETED_KEYS = "deletedKeys";

    private final OutfitViewCache outfitViewCache;
    private final ChunkedJobRunner runner;

    @Override
    public String type() {
        return TYPE;
    }

    @Override
    public String labelKey() {
        return "admin.job.clearOutfitCache";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of();
    }

    @Override
    public long total(JobParameters parameters) {
        return 1;
    }

    @Override
    public void run(JobContext context) {
        runner.runOnce(context,
                () -> context.incrementSummary(DELETED_KEYS, outfitViewCache.clearAll()));
    }
}
