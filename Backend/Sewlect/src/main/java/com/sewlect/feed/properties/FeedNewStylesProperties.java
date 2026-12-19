package com.sewlect.feed.properties;

import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "feed.mix.new-styles")
public record FeedNewStylesProperties(
        @Positive int tagsPerRefill
) {
}
