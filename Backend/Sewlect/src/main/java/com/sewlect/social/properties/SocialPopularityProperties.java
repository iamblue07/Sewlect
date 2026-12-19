package com.sewlect.social.properties;

import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "social.popularity")
public record SocialPopularityProperties(
        @Positive long refreshIntervalMs,
        @Positive int recentDays
) {
}
