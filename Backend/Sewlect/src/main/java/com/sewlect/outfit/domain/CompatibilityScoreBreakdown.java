package com.sewlect.outfit.domain;

import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;

public record CompatibilityScoreBreakdown(
        BigDecimal colorScore,
        BigDecimal layeringScore,
        BigDecimal structuredScore,
        BigDecimal embeddingScore,
        @Nullable BigDecimal finalScore
) {
}