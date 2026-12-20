package com.sewlect.tryon.properties;

import com.sewlect.common.ratelimit.RateLimitPolicy;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;
import java.time.Duration;

@Validated
@ConfigurationProperties(prefix = "tryon")
public record TryonProperties(
        @Positive int rateLimitPerHour,
        @PositiveOrZero int maxRetriesPerItem,
        @Positive long retryBackoffMs,
        @Positive long pollIntervalMs,
        @Positive long pollTimeoutMs,
        @Positive long jobTimeoutMs,
        @Positive long staleInFlightThresholdMs,
        @Positive long staleSweepIntervalMs,
        @NotNull Duration rateLimitWindow
) {

    public RateLimitPolicy submitPolicy() {
        return new RateLimitPolicy("tryon-submit", rateLimitPerHour, rateLimitWindow);
    }
}