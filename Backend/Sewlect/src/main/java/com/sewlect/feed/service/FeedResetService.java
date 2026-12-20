package com.sewlect.feed.service;

import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.feed.properties.FeedProperties;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.util.OptionalInt;
import java.util.UUID;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(FeedProperties.class)
public class FeedResetService {

    private final FeedEntryPersistenceService feedEntryPersistenceService;
    private final FeedProperties feedProperties;
    private final RateLimiter rateLimiter;

    public OptionalInt tryClearUnseen(UUID userId) {
        if (!rateLimiter.tryConsume(userId.toString(), feedProperties.resetPolicy())) {
            return OptionalInt.empty();
        }
        return OptionalInt.of(feedEntryPersistenceService.deleteUnseen(userId));
    }
}
