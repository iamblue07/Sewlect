package com.sewlect.feed.properties;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "feed.first-page")
public record FeedFirstPageProperties(
        @Positive long waitMs,
        @Positive long pollMs
) {

    @AssertTrue(message = "feed.first-page.poll-ms must be shorter than feed.first-page.wait-ms")
    public boolean isPollShorterThanWait() {
        return pollMs < waitMs;
    }
}
