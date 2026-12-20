package com.sewlect.feed.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.service.ProductChangeListener;
import com.sewlect.feed.properties.FeedUpkeepProperties;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.outfit.service.OutfitItemQueryService;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(FeedUpkeepProperties.class)
public class FeedUpkeepService implements ProductChangeListener {


    private static final UUID BEFORE_FIRST = new UUID(0L, 0L);

    private final OutfitItemQueryService outfitItemQueryService;
    private final FeedEntryPersistenceService feedEntryPersistenceService;
    private final FeedEntryRepository feedEntryRepository;
    private final FeedUpkeepProperties properties;

    @Override
    public void productsChanged(Collection<UUID> productIds, ProductChangeKind kind) {
        if (!kind.invalidatesOutfits()) {
            return;
        }
        List<UUID> outfitIds = outfitItemQueryService.findOutfitIdsHoldingProducts(productIds);
        long deleted = dropUnseenEntries(outfitIds);
        log.info("Dropped {} unseen feed entries of {} outfit(s) after {} product change(s)", deleted,
                outfitIds.size(), productIds.size());
    }

    public long countQueuedOutfits() {
        return feedEntryRepository.countUnseenOutfits();
    }

    public List<UUID> findQueuedOutfitIdsAfter(@Nullable UUID after, int limit) {
        return feedEntryRepository.findUnseenOutfitIdsAfter(after != null ? after : BEFORE_FIRST, limit);
    }

    public long dropUnseenEntries(List<UUID> outfitIds) {
        long deleted = 0;
        int chunkSize = properties.deleteChunkSize();
        for (int from = 0; from < outfitIds.size(); from += chunkSize) {
            List<UUID> chunk = outfitIds.subList(from, Math.min(from + chunkSize, outfitIds.size()));
            deleted += feedEntryPersistenceService.deleteUnseenForOutfits(chunk);
        }
        return deleted;
    }
}
