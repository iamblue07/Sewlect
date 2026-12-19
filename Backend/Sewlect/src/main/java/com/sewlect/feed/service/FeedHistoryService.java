package com.sewlect.feed.service;

import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.feed.repository.FeedEntryRepository.RecentFeedItem;
import com.sewlect.outfit.service.FeedHistorySource;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
public class FeedHistoryService implements FeedHistorySource {

    private final FeedEntryRepository feedEntryRepository;

    @Override
    @Transactional(readOnly = true)
    public List<Set<UUID>> recentItemSets(UUID userId, int limit) {
        if (limit <= 0) {
            return List.of();
        }
        Map<UUID, Set<UUID>> itemSets = new LinkedHashMap<>();
        for (RecentFeedItem item : feedEntryRepository.findRecentItems(userId, limit)) {
            itemSets.computeIfAbsent(item.getOutfitId(), ignored -> new HashSet<>()).add(item.getProductId());
        }
        return itemSets.values().stream().map(Set::copyOf).toList();
    }
}
