package com.sewlect.feed.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.service.ProductChangeListener;
import com.sewlect.outfit.service.OutfitItemQueryService;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
public class FeedUpkeepService implements ProductChangeListener {

    public static final int DELETE_CHUNK = 500;

    private final OutfitItemQueryService outfitItemQueryService;
    private final FeedEntryPersistenceService feedEntryPersistenceService;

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

    public List<UUID> findOutfitIdsHoldingProducts(Collection<UUID> productIds) {
        return outfitItemQueryService.findOutfitIdsHoldingProducts(productIds).stream().sorted().toList();
    }

    public long dropUnseenEntries(List<UUID> outfitIds) {
        long deleted = 0;
        for (int from = 0; from < outfitIds.size(); from += DELETE_CHUNK) {
            List<UUID> chunk = outfitIds.subList(from, Math.min(from + DELETE_CHUNK, outfitIds.size()));
            deleted += feedEntryPersistenceService.deleteUnseenForOutfits(chunk);
        }
        return deleted;
    }
}
