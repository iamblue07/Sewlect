package com.sewlect.outfit.pipeline;

import com.sewlect.common.job.domain.ChunkPlan;
import com.sewlect.common.job.domain.ChunkResult;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.common.job.support.ChunkedJobRunner;
import com.sewlect.outfit.domain.RescoreOutcome;
import com.sewlect.outfit.properties.OutfitRescoreProperties;
import com.sewlect.outfit.service.OutfitRescoreService;
import com.sewlect.outfit.support.OutfitViewCache;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Component;

import java.util.Set;
import java.util.UUID;
import java.util.function.Function;

@Component
@AllArgsConstructor
@EnableConfigurationProperties(OutfitRescoreProperties.class)
public class OutfitRescoreJobHandler implements JobHandler {

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "OUTFIT_RESCORE";
    // Summary keys are part of the job API: stored results and the admin app read them by name.
    public static final String RESCORED = "rescored";
    public static final String SKIPPED = "skipped";

    private final OutfitRescoreService outfitRescoreService;
    private final OutfitViewCache outfitViewCache;
    private final OutfitRescoreProperties properties;
    private final ChunkedJobRunner runner;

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
        ChunkPlan<UUID> plan = ChunkPlan.<UUID>builder()
                .startAfter(context.checkpoint().map(UUID::fromString).orElse(null))
                .chunkSize(properties.chunkSize())
                .nextChunk(outfitRescoreService::findPendingAfter)
                .idOf(Function.identity())
                .checkpoint(UUID::toString)
                .build();
        runner.forEachChunk(context, plan, chunk -> {
            RescoreOutcome outcome = outfitRescoreService.rescore(chunk);
            outfitViewCache.evict(outcome.rescored());
            context.incrementSummary(RESCORED, outcome.rescored().size());
            context.incrementSummary(SKIPPED, outcome.skipped());
            return new ChunkResult(chunk.size(), 0);
        });
    }
}
