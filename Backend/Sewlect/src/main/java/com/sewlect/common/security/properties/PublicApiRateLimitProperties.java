package com.sewlect.common.security.properties;

import com.sewlect.common.ratelimit.RateLimitPolicy;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.time.Duration;

@Validated
@ConfigurationProperties(prefix = "public-api.rate-limit")
public record PublicApiRateLimitProperties(
        @Positive int perIpLimit,
        @NotNull Duration window
) {

    public RateLimitPolicy ipPolicy() {
        return new RateLimitPolicy("public-ip", perIpLimit, window);
    }
}
