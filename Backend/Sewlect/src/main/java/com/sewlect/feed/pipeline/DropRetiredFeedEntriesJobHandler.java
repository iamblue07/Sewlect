package com.sewlect.feed.pipeline;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.feed.service.FeedUpkeepService;
import com.sewlect.outfit.enums.OutfitDefect;
import com.sewlect.outfit.service.OutfitDefectService;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Component
@AllArgsConstructor
public class DropRetiredFeedEntriesJobHandler implements JobHandler {

    public static final String TYPE = "DROP_RETIRED_FEED_ENTRIES";
    public static final String DROPPED = "dropped";
    public static final Map<OutfitDefect, String> DROPPED_BY_DEFECT = Map.of(
            OutfitDefect.RETIRED, "droppedRetired",
            OutfitDefect.UNPROFILED, "droppedUnprofiled",
            OutfitDefect.RULE_BREAKING, "droppedRuleBreaking");

    private final FeedUpkeepService feedUpkeepService;
    private final OutfitDefectService outfitDefectService;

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
        UUID after = context.checkpoint().map(UUID::fromString).orElse(null);
        while (!context.cancelRequested()) {
            List<UUID> chunk = feedUpkeepService.findQueuedOutfitIdsAfter(after, FeedUpkeepService.DELETE_CHUNK);
            if (chunk.isEmpty()) {
                return;
            }
            outfitDefectService.findDefects(chunk).forEach((defect, outfitIds) -> {
                long dropped = feedUpkeepService.dropUnseenEntries(outfitIds);
                context.incrementSummary(DROPPED_BY_DEFECT.get(defect), dropped);
                context.incrementSummary(DROPPED, dropped);
            });
            after = chunk.getLast();
            context.saveCheckpoint(after.toString());
            context.reportProgress(chunk.size(), 0);
        }
    }
}
