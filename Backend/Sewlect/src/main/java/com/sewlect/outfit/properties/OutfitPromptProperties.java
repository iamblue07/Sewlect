package com.sewlect.outfit.properties;

import com.sewlect.common.ratelimit.RateLimitPolicy;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;
import java.time.Duration;

@Validated
@ConfigurationProperties(prefix = "outfit.prompt")
public record OutfitPromptProperties(
        @Positive int maxBlueprints,
        @Positive int rateLimitPerHour,
        @Positive int batchSize,
        @NotBlank String genericPhrase,
        @NotNull Duration rateLimitWindow
) {

    public RateLimitPolicy generationPolicy() {
        return new RateLimitPolicy("outfit-prompt-generation", rateLimitPerHour, rateLimitWindow);
    }

    public RateLimitPolicy refinementPolicy() {
        return new RateLimitPolicy("outfit-prompt-refinement", rateLimitPerHour, rateLimitWindow);
    }
}
