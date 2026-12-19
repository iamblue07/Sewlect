package com.sewlect.outfit.pipeline;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.outfit.domain.RescoreOutcome;
import com.sewlect.outfit.service.OutfitRescoreService;
import com.sewlect.outfit.support.OutfitViewCache;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Set;
import java.util.UUID;

@Component
@AllArgsConstructor
public class OutfitRescoreJobHandler implements JobHandler {

    public static final String TYPE = "OUTFIT_RESCORE";
    public static final String RESCORED = "rescored";
    public static final String SKIPPED = "skipped";
    static final int CHUNK = 200;

    private final OutfitRescoreService outfitRescoreService;
    private final OutfitViewCache outfitViewCache;

    @Override
    public String type() {
        return TYPE;
    }

    @Override
    public String labelKey() {
        return "admin.job.outfitRescore";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of();
    }

    @Override
    public long total(JobParameters parameters) {
        return outfitRescoreService.countPending();
    }

    @Override
    public void run(JobContext context) {
        UUID after = context.checkpoint().map(UUID::fromString).orElse(null);
        while (!context.cancelRequested()) {
            List<UUID> chunk = outfitRescoreService.findPendingAfter(after, CHUNK);
            if (chunk.isEmpty()) {
                return;
            }
            RescoreOutcome outcome = outfitRescoreService.rescore(chunk);
            outfitViewCache.evict(outcome.rescored());
            context.incrementSummary(RESCORED, outcome.rescored().size());
            context.incrementSummary(SKIPPED, outcome.skipped());
            after = chunk.getLast();
            context.saveCheckpoint(after.toString());
            context.reportProgress(chunk.size(), 0);
        }
    }
}
