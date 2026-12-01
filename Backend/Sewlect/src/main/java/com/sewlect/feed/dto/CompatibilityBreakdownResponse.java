package com.sewlect.feed.dto;

import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;

public record CompatibilityBreakdownResponse(
        BigDecimal colorScore,
        BigDecimal layeringScore,
        BigDecimal structuredScore,
        BigDecimal embeddingScore,
        @Nullable BigDecimal finalScore
) {
}