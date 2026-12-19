package com.sewlect.feed.properties;

import jakarta.validation.constraints.Min;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "feed.mix.liked-by-others")
public record FeedPopularProperties(
        @Min(1) int minLikes,
        @Min(1) int overfetch
) {
}
