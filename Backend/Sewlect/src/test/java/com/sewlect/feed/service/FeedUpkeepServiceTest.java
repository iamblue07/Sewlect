package com.sewlect.feed.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.outfit.service.OutfitItemQueryService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedUpkeepServiceTest {

    @Mock
    private OutfitItemQueryService outfitItemQueryService;

    @Mock
    private FeedEntryPersistenceService feedEntryPersistenceService;

    private FeedUpkeepService service;

    @BeforeEach
    void setUp() {
        service = new FeedUpkeepService(outfitItemQueryService, feedEntryPersistenceService);
    }

    @Test
    void productsChanged_withDrop_deletesUnseenEntriesOfTheOutfitsHoldingThem() {
        Set<UUID> productIds = Set.of(UUID.randomUUID());
        List<UUID> outfitIds = List.of(UUID.randomUUID());
        when(outfitItemQueryService.findOutfitIdsHoldingProducts(productIds)).thenReturn(outfitIds);

        service.productsChanged(productIds, ProductChangeKind.RETIRED);

        verify(feedEntryPersistenceService).deleteUnseenForOutfits(outfitIds);
    }

    @Test
    void productsChanged_withoutDrop_leavesTheFeedAlone() {
        service.productsChanged(Set.of(UUID.randomUUID()), ProductChangeKind.ATTRIBUTES_CHANGED);

        verifyNoInteractions(outfitItemQueryService, feedEntryPersistenceService);
    }

    @Test
    void dropUnseenEntries_deletesInChunksAndSumsTheCount() {
        List<UUID> outfitIds = IntStream.range(0, FeedUpkeepService.DELETE_CHUNK + 1).mapToObj(i -> UUID.randomUUID()).toList();
        when(feedEntryPersistenceService.deleteUnseenForOutfits(any())).thenReturn(3, 1);

        long deleted = service.dropUnseenEntries(outfitIds);

        assertThat(deleted).isEqualTo(4);
        verify(feedEntryPersistenceService, times(2)).deleteUnseenForOutfits(any());
    }
}
