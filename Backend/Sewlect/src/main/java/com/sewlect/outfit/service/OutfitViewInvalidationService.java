package com.sewlect.outfit.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.service.ProductChangeListener;
import com.sewlect.outfit.support.OutfitViewCache;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
public class OutfitViewInvalidationService implements ProductChangeListener {

    private final OutfitItemQueryService outfitItemQueryService;
    private final OutfitViewCache outfitViewCache;

    @Override
    public void productsChanged(Collection<UUID> productIds, ProductChangeKind kind) {
        List<UUID> outfitIds = outfitItemQueryService.findOutfitIdsHoldingProducts(productIds);
        outfitViewCache.evict(outfitIds);
        log.info("Evicted the outfit views of {} outfit(s) after {} product change(s)", outfitIds.size(), productIds.size());
    }
}
