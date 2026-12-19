package com.sewlect.outfit.properties;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.math.BigDecimal;

@Validated
@ConfigurationProperties(prefix = "outfit.generation")
public record OutfitGenerationProperties(
        @Positive int batchSize,
        @Positive int maxGenerationAttempts,
        @NotNull BigDecimal budgetTolerance
) {
}
