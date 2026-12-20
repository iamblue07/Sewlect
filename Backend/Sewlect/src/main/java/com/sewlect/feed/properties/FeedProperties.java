package com.sewlect.feed.properties;

import com.sewlect.common.ratelimit.RateLimitPolicy;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;
import java.time.Duration;

@Validated
@ConfigurationProperties(prefix = "feed")
public record FeedProperties(
        @Positive int pageSize,
        @Positive int refillThreshold,
        @Positive long refillLockTtlMs,
        @Positive int resetRateLimitPerHour,
        @Positive int topUpRateLimitPerHour,
        @NotNull Duration resetRateLimitWindow,
        @NotNull Duration topUpRateLimitWindow
) {

    public RateLimitPolicy resetPolicy() {
        return new RateLimitPolicy("feed-reset", resetRateLimitPerHour, resetRateLimitWindow);
    }

    public RateLimitPolicy topUpPolicy() {
        return new RateLimitPolicy("feed-top-up", topUpRateLimitPerHour, topUpRateLimitWindow);
    }
}