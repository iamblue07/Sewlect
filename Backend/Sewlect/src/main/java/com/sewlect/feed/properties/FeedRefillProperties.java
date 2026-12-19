package com.sewlect.feed.properties;

import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "feed.refill")
public record FeedRefillProperties(
        @PositiveOrZero int maxRecomposes
) {
}
