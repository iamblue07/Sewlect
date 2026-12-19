package com.sewlect.feed.service;

import com.sewlect.feed.dto.FeedCursor;
import com.sewlect.feed.entity.FeedEntry;
import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.outfit.entity.Outfit;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.data.domain.Limit;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@AllArgsConstructor
public class FeedEntryPersistenceService {

    private final FeedEntryRepository feedEntryRepository;
    private final Clock clock;

    @Transactional
    public int enqueue(UUID userId, List<Outfit> outfitsInOrder, Map<UUID, BigDecimal> rankScores,
                       Map<UUID, FeedSource> sources) {
        if (outfitsInOrder.isEmpty()) {
            return 0;
        }
        feedEntryRepository.lockQueue(userId);
        LocalDateTime now = LocalDateTime.now(clock);
        int saved = 0;
        for (Outfit outfit : outfitsInOrder) {
            saved += feedEntryRepository.insertIfAbsent(UUID.randomUUID(), userId, outfit.getId(),
                    rankScores.get(outfit.getId()), sources.get(outfit.getId()).name(), now);
        }
        return saved;
    }

    @Transactional
    public List<FeedEntry> takePage(UUID userId, @Nullable FeedCursor after, int pageSize) {
        feedEntryRepository.lockQueue(userId);
        Limit limit = Limit.of(pageSize);
        List<FeedEntry> page = after == null
                ? feedEntryRepository.findFirstUnseen(userId, limit)
                : feedEntryRepository.findUnseenAfter(userId, after.position(), limit);
        if (!page.isEmpty()) {
            feedEntryRepository.markShown(page.stream().map(FeedEntry::getId).toList(), LocalDateTime.now(clock));
        }
        return page;
    }

    @Transactional(readOnly = true)
    public long countWaiting(UUID userId, @Nullable FeedCursor after) {
        return after == null
                ? feedEntryRepository.countByUserIdAndShownAtIsNull(userId)
                : feedEntryRepository.countByUserIdAndShownAtIsNullAndPositionGreaterThan(userId, after.position());
    }

    @Transactional
    public int deleteUnseenForOutfits(Collection<UUID> outfitIds) {
        if (outfitIds.isEmpty()) {
            return 0;
        }
        return feedEntryRepository.deleteUnseenByOutfitIdIn(outfitIds);
    }

    @Transactional
    public int deleteUnseen(UUID userId) {
        return feedEntryRepository.deleteByUserIdAndShownAtIsNull(userId);
    }
}
