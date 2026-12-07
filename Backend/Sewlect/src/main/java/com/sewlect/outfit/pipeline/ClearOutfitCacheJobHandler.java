package com.sewlect.outfit.pipeline;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.outfit.support.OutfitViewCache;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.Set;

@Component
@AllArgsConstructor
public class ClearOutfitCacheJobHandler implements JobHandler {

    public static final String TYPE = "CLEAR_OUTFIT_CACHE";
    public static final String DELETED_KEYS = "deletedKeys";

    private final OutfitViewCache outfitViewCache;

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
        if (context.remaining() == 0) {
            return;
        }
        context.runLongStep(() -> context.incrementSummary(DELETED_KEYS, outfitViewCache.clearAll()));
        context.reportProgress(1, 0);
    }
}
