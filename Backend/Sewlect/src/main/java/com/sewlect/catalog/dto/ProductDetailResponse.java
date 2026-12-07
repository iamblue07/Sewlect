package com.sewlect.catalog.dto;

import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

public record ProductDetailResponse(
        UUID productId,
        @Nullable String productDisplayName,
        @Nullable String imageUrl,
        @Nullable BigDecimal basePrice,
        @Nullable String currency,
        @Nullable GarmentRole garmentRole,
        @Nullable String articleType,
        @Nullable String gender,
        @Nullable String baseColour,
        @Nullable String primaryColor,
        @Nullable String secondaryColor,
        @Nullable String fit,
        @Nullable String silhouette,
        @Nullable String pattern,
        @Nullable String materialGuess,
        @Nullable String formality,
        @Nullable String occasion,
        @Nullable String season,
        @Nullable String usage,
        @Nullable String description,
        List<ProductStyleTagResponse> styleTags,
        boolean available
) {
}
