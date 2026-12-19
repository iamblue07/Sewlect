package com.sewlect.feed.service;

import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.feed.repository.FeedEntryRepository.RecentFeedItem;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedHistoryServiceTest {

    @Mock
    private FeedEntryRepository feedEntryRepository;

    private FeedHistoryService service;
    private final UUID userId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        service = new FeedHistoryService(feedEntryRepository);
    }

    @Test
    void recentItemSets_groupsThePiecesByOutfitKeepingTheNewestFirst() {
        UUID newest = UUID.randomUUID();
        UUID older = UUID.randomUUID();
        UUID shirt = UUID.randomUUID();
        UUID jeans = UUID.randomUUID();
        UUID boots = UUID.randomUUID();
        when(feedEntryRepository.findRecentItems(userId, 5)).thenReturn(List.of(item(newest, shirt),
                item(newest, boots), item(older, shirt), item(older, jeans)));

        List<Set<UUID>> itemSets = service.recentItemSets(userId, 5);

        assertThat(itemSets).containsExactly(Set.of(shirt, boots), Set.of(shirt, jeans));
    }

    @Test
    void recentItemSets_noLimit_neverQueries() {
        assertThat(service.recentItemSets(userId, 0)).isEmpty();
        verifyNoInteractions(feedEntryRepository);
    }

    private static RecentFeedItem item(UUID outfitId, UUID productId) {
        return new RecentFeedItem() {
            @Override
            public UUID getOutfitId() {
                return outfitId;
            }

            @Override
            public UUID getProductId() {
                return productId;
            }
        };
    }
}
