package com.sewlect.common.ratelimit;

import java.time.Duration;

public record RateLimitPolicy(String operationKey, int limit, Duration window) {

    public RateLimitPolicy withLimit(int newLimit) {
        return new RateLimitPolicy(operationKey, newLimit, window);
    }
}
