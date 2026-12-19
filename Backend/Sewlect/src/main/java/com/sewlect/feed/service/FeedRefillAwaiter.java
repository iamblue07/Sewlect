package com.sewlect.feed.service;

import com.sewlect.feed.dto.FeedCursor;
import com.sewlect.feed.properties.FeedFirstPageProperties;
import com.sewlect.feed.enums.RefillWait;
import com.sewlect.feed.support.FeedRefillGuard;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.UUID;

@Component
@AllArgsConstructor
@EnableConfigurationProperties(FeedFirstPageProperties.class)
public class FeedRefillAwaiter {

    private final FeedRefillGuard feedRefillGuard;
    private final FeedEntryPersistenceService feedEntryPersistenceService;
    private final FeedFirstPageProperties properties;

    public RefillWait await(UUID userId, @Nullable FeedCursor after) {
        long deadline = System.nanoTime() + Duration.ofMillis(properties.waitMs()).toNanos();
        boolean waited = false;
        while (true) {
            boolean running = feedRefillGuard.isClaimed(userId);
            if (feedEntryPersistenceService.countWaiting(userId, after) > 0) {
                return RefillWait.ENTRIES_WAITING;
            }
            if (!running) {
                return waited ? RefillWait.STILL_EMPTY : RefillWait.NO_REFILL;
            }
            if (System.nanoTime() - deadline >= 0 || !pause()) {
                return RefillWait.STILL_EMPTY;
            }
            waited = true;
        }
    }

    private boolean pause() {
        try {
            Thread.sleep(properties.pollMs());
            return true;
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            return false;
        }
    }
}
