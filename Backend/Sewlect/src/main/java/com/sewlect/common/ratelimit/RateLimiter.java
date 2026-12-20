package com.sewlect.common.ratelimit;

import com.sewlect.common.ratelimit.domain.RateLimitUsage;

import java.time.Duration;

public interface RateLimiter {

    default boolean tryConsume(String subject, String operationKey, int limit, Duration window) {
        return tryConsume(subject, operationKey, limit, window, 1);
    }

    boolean tryConsume(String subject, String operationKey, int limit, Duration window, int permits);

    default boolean tryConsume(String subject, RateLimitPolicy policy) {
        return tryConsume(subject, policy.operationKey(), policy.limit(), policy.window());
    }

    default boolean tryConsume(String subject, RateLimitPolicy policy, int permits) {
        return tryConsume(subject, policy.operationKey(), policy.limit(), policy.window(), permits);
    }

    default boolean isExhausted(String subject, RateLimitPolicy policy) {
        return isExhausted(subject, policy.operationKey(), policy.limit());
    }

    default RateLimitUsage usage(String subject, RateLimitPolicy policy) {
        return usage(subject, policy.operationKey());
    }

    boolean isExhausted(String subject, String operationKey, int limit);

    RateLimitUsage usage(String subject, String operationKey);
}
