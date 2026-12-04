package com.sewlect.common.ratelimit.domain;

import org.jspecify.annotations.Nullable;

import java.time.Duration;

public record RateLimitUsage(int used, @Nullable Duration windowRemaining) {

    private static final RateLimitUsage NONE = new RateLimitUsage(0, null);

    public static RateLimitUsage none() {
        return NONE;
    }
}
