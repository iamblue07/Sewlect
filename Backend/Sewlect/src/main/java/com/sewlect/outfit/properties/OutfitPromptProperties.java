package com.sewlect.outfit.properties;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "outfit.prompt")
public record OutfitPromptProperties(
        int maxBlueprints,
        int rateLimitPerHour,
        int batchSize,
        String genericPhrase
) {
}
