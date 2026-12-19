package com.sewlect.feed.service;

import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.feed.properties.FeedProperties;
import com.sewlect.identity.service.SeasonPreferenceListener;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(FeedProperties.class)
public class FeedSeasonResetService implements SeasonPreferenceListener {

    private final FeedEntryPersistenceService feedEntryPersistenceService;
    private final FeedProperties feedProperties;
    private final RateLimiter rateLimiter;

    @Override
    public boolean seasonPreferenceChanged(UUID userId) {
        if (!rateLimiter.tryConsume(userId.toString(), FeedGenerationService.RESET_OPERATION_KEY,
                feedProperties.resetRateLimitPerHour(), Duration.ofHours(1))) {
            log.info("Season setting changed for user {} with the feed-reset budget spent; the unseen feed stays "
                    + "and the new setting applies from the next refill", userId);
            return false;
        }
        int deleted = feedEntryPersistenceService.deleteUnseen(userId);
        log.debug("Season setting changed for user {}: {} unseen entries deleted", userId, deleted);
        return true;
    }
}
