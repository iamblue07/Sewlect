package com.sewlect.outfit.dto;

import com.sewlect.outfit.domain.CompatibilityScoreBreakdown;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.util.UUID;

public record AlternativeCandidateResponse(
        UUID productId,
        @Nullable String productDisplayName,
        @Nullable String imageUrl,
        BigDecimal basePrice,
        CompatibilityScoreBreakdown projectedBreakdown
) {
}