package com.sewlect.feed.properties;

import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "feed.upkeep")
public record FeedUpkeepProperties(
        @Positive int deleteChunkSize
) {
}
