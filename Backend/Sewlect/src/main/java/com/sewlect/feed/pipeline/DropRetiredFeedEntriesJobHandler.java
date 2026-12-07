package com.sewlect.feed.pipeline;

import com.sewlect.catalog.service.ProductRetirementService;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.feed.service.FeedUpkeepService;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Set;
import java.util.UUID;

@Component
@AllArgsConstructor
public class DropRetiredFeedEntriesJobHandler implements JobHandler {

    public static final String TYPE = "DROP_RETIRED_FEED_ENTRIES";
    public static final String DELETED_ENTRIES = "deletedEntries";

    private final ProductRetirementService productRetirementService;
    private final FeedUpkeepService feedUpkeepService;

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
        return outfitIds().size();
    }

    @Override
    public void run(JobContext context) {
        UUID after = context.checkpoint().map(UUID::fromString).orElse(null);
        List<UUID> pending = outfitIds().stream()
                .filter(outfitId -> after == null || outfitId.compareTo(after) > 0)
                .limit(context.remaining())
                .toList();
        for (int from = 0; from < pending.size() && !context.cancelRequested(); from += FeedUpkeepService.DELETE_CHUNK) {
            List<UUID> chunk = pending.subList(from, Math.min(from + FeedUpkeepService.DELETE_CHUNK, pending.size()));
            context.incrementSummary(DELETED_ENTRIES, feedUpkeepService.dropUnseenEntries(chunk));
            context.saveCheckpoint(chunk.getLast().toString());
            context.reportProgress(chunk.size(), 0);
        }
    }

    private List<UUID> outfitIds() {
        return feedUpkeepService.findOutfitIdsHoldingProducts(productRetirementService.findRetiredIds());
    }
}
