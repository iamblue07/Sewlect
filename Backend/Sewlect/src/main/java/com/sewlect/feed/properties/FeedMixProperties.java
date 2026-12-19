package com.sewlect.feed.properties;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "feed.mix")
public record FeedMixProperties(
        @PositiveOrZero int forYou,
        @PositiveOrZero int newStyles,
        @PositiveOrZero int likedByOthers
) {

    @AssertTrue(message = "at least one of feed.mix.for-you, new-styles and liked-by-others must be positive")
    public boolean isAnyShareSet() {
        return forYou + newStyles + likedByOthers > 0;
    }
}
