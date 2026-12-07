package com.sewlect.outfit.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.outfit.support.OutfitViewCache;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class OutfitViewInvalidationServiceTest {

    @Mock
    private OutfitItemQueryService outfitItemQueryService;

    @Mock
    private OutfitViewCache outfitViewCache;

    @InjectMocks
    private OutfitViewInvalidationService service;

    @Test
    void productsChanged_evictsTheViewsOfEveryOutfitHoldingThem() {
        Set<UUID> productIds = Set.of(UUID.randomUUID());
        List<UUID> outfitIds = List.of(UUID.randomUUID(), UUID.randomUUID());
        when(outfitItemQueryService.findOutfitIdsHoldingProducts(productIds)).thenReturn(outfitIds);

        service.productsChanged(productIds, ProductChangeKind.ATTRIBUTES_CHANGED);

        verify(outfitViewCache).evict(outfitIds);
    }
}
