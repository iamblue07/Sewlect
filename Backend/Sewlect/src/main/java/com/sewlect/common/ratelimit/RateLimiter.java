package com.sewlect.common.ratelimit;

import com.sewlect.common.ratelimit.domain.RateLimitUsage;

import java.time.Duration;

public interface RateLimiter {

    default boolean tryConsume(String subject, String operationKey, int limit, Duration window) {
        return tryConsume(subject, operationKey, limit, window, 1);
    }

    boolean tryConsume(String subject, String operationKey, int limit, Duration window, int permits);

    boolean isExhausted(String subject, String operationKey, int limit);

    RateLimitUsage usage(String subject, String operationKey);
}
