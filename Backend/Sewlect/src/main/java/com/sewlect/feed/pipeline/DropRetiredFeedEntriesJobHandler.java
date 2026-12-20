package com.sewlect.feed.pipeline;

import com.sewlect.common.job.domain.ChunkPlan;
import com.sewlect.common.job.domain.ChunkResult;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.common.job.support.ChunkedJobRunner;
import com.sewlect.feed.properties.FeedUpkeepProperties;
import com.sewlect.feed.service.FeedUpkeepService;
import com.sewlect.outfit.enums.OutfitDefect;
import com.sewlect.outfit.service.OutfitDefectService;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;

@Component
@AllArgsConstructor
public class DropRetiredFeedEntriesJobHandler implements JobHandler {

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "DROP_RETIRED_FEED_ENTRIES";
    // Summary keys are part of the job API: stored results and the admin app read them by name.
    public static final String DROPPED = "dropped";
    public static final Map<OutfitDefect, String> DROPPED_BY_DEFECT = Map.of(
            OutfitDefect.RETIRED, "droppedRetired",
            OutfitDefect.UNPROFILED, "droppedUnprofiled",
            OutfitDefect.RULE_BREAKING, "droppedRuleBreaking");

    private final FeedUpkeepService feedUpkeepService;
    private final OutfitDefectService outfitDefectService;
    private final FeedUpkeepProperties properties;
    private final ChunkedJobRunner runner;

    @Override
    public String type() {
        return TYPE;
    }

    @Override
    public String labelKey() {
        return "admin.job.dropRetiredFeedEntries";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of();
    }

    @Override
    public long total(JobParameters parameters) {
        return feedUpkeepService.countQueuedOutfits();
    }

    @Override
    public void run(JobContext context) {
        ChunkPlan<UUID> plan = ChunkPlan.<UUID>builder()
                .startAfter(context.checkpoint().map(UUID::fromString).orElse(null))
                .chunkSize(properties.deleteChunkSize())
                .nextChunk(feedUpkeepService::findQueuedOutfitIdsAfter)
                .idOf(Function.identity())
                .checkpoint(UUID::toString)
                .build();
        runner.forEachChunk(context, plan, chunk -> {
            outfitDefectService.findDefects(chunk).forEach((defect, outfitIds) -> {
                long dropped = feedUpkeepService.dropUnseenEntries(outfitIds);
                context.incrementSummary(DROPPED_BY_DEFECT.get(defect), dropped);
                context.incrementSummary(DROPPED, dropped);
            });
            return new ChunkResult(chunk.size(), 0);
        });
    }
}
