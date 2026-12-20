package com.sewlect.feed.properties;

import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "feed.executor")
public record FeedExecutorProperties(
        @Positive int corePoolSize,
        @Positive int maxPoolSize,
        @PositiveOrZero int queueCapacity
) {
}
