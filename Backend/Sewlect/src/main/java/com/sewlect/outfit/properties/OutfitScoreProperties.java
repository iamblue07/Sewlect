package com.sewlect.outfit.properties;

import jakarta.validation.Valid;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "outfit.score")
public record OutfitScoreProperties(
        @Valid @NotNull Weights weights,
        @DecimalMin("0") @DecimalMax("1") double duplicateSimilarity,
        @DecimalMin("0") @DecimalMax("1") double duplicateFactor
) {

    private static final double SUM_TOLERANCE = 1e-6;

    public record Weights(
            @DecimalMin("0") double embedding,
            @DecimalMin("0") double color,
            @DecimalMin("0") double formality,
            @DecimalMin("0") double pattern,
            @DecimalMin("0") double layering
    ) {

        @AssertTrue(message = "the score weights must add up to 1")
        public boolean isSumOne() {
            return Math.abs(embedding + color + formality + pattern + layering - 1.0) < SUM_TOLERANCE;
        }

        public double structured() {
            return color + formality + pattern + layering;
        }
    }
}
