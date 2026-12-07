package com.sewlect.feed.service;

import com.sewlect.feed.entity.FeedEntry;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.identity.entity.User;
import com.sewlect.outfit.entity.Outfit;
import lombok.AllArgsConstructor;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Service
@AllArgsConstructor
public class FeedEntryPersistenceService {

    private final FeedEntryRepository feedEntryRepository;

    public boolean saveIfAbsent(User user, Outfit outfit, BigDecimal rankScore) {
        FeedEntry entry = FeedEntry.builder()
                .user(user)
                .outfit(outfit)
                .rankScore(rankScore)
                .build();
        try {
            feedEntryRepository.saveAndFlush(entry);
            return true;
        } catch (DataIntegrityViolationException e) {
            return false;
        }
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

    @Transactional
    public void markShown(List<UUID> ids, LocalDateTime shownAt) {
        feedEntryRepository.markShown(ids, shownAt);
    }
}